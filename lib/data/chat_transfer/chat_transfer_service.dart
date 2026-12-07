import 'dart:convert';

import 'package:drift/drift.dart';

import '../ai/message_format_parser.dart';
import '../ai/prompt_builder.dart';
import '../db/database.dart';
import '../korean_josa.dart';
import '../repositories/character_repository.dart';
import '../repositories/chat_session_repository.dart';
import '../repositories/chat_turn_repository.dart';

class ChatTransferException implements Exception {
  ChatTransferException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 대화방 하나를 SillyTavern 호환 JSONL 또는 읽기용 텍스트로 내보내고, SillyTavern 대화
/// JSONL을 플롯의 새 대화방으로 가져온다.
///
/// SillyTavern은 메시지 하나에 화자가 한 명이지만 이 앱의 AI 턴은 여러 화자의 말풍선으로
/// 이루어진다. 그래서 `mes`에는 읽을 수 있는 본문을 넣고, 원문(`@이름:` 형식)은
/// `extra.microzed`에 따로 담아 이 앱으로 다시 가져올 때 말풍선까지 그대로 되살린다.
/// 첨부/스냅샷 이미지는 내보내지 않는다.
class ChatTransferService {
  ChatTransferService(this._db)
      : _characterRepo = CharacterRepository(_db),
        _sessionRepo = ChatSessionRepository(_db),
        _turnRepo = ChatTurnRepository(_db);

  final AppDatabase _db;
  final CharacterRepository _characterRepo;
  final ChatSessionRepository _sessionRepo;
  final ChatTurnRepository _turnRepo;

  static const _extraKey = 'microzed';

  Future<String> exportJsonl({required int sessionId, required String userName}) async {
    final session = await _requireSession(sessionId);
    final characters = await _characterRepo.getByPlot(session.plotId);
    final primaryName = PromptBuilder.primaryCharacterName(characters) ?? '';

    final lines = <Map<String, dynamic>>[
      {
        'user_name': userName,
        'character_name': primaryName,
        'create_date': session.createdAt.toUtc().toIso8601String(),
        'chat_metadata': {
          if (session.authorNote.isNotEmpty) ...{
            'note_prompt': session.authorNote,
            'note_interval': 1,
            'note_depth': session.authorNoteDepth,
            'note_position': 1, // 대화 중간(depth)에 삽입
            'note_role': 0, // system
          },
        },
      },
    ];

    final exportedTurns = <int>{};
    for (final item in await _turnRepo.timelineOnce(sessionId)) {
      final turn = item.turn;
      if (turn == null) {
        if (item.message.senderType != MessageSender.user) continue;
        lines.add({
          'name': userName,
          'is_user': true,
          'is_system': false,
          'send_date': item.message.createdAt.toUtc().toIso8601String(),
          'mes': item.message.content,
          'extra': <String, dynamic>{},
        });
        continue;
      }
      if (!exportedTurns.add(turn.id)) continue;

      final raws = <String>[];
      var activeIndex = 0;
      final versionCount = await _turnRepo.nextVersionIndex(turn.id);
      for (var version = 0; version < versionCount; version++) {
        final raw = PromptBuilder.reconstructRawText(
          messages: await _turnRepo.getVersionMessages(turn.id, version),
          characters: characters,
        );
        if (raw.trim().isEmpty) continue;
        if (version == turn.activeVersionIndex) activeIndex = raws.length;
        raws.add(raw);
      }
      if (raws.isEmpty) continue;

      final swipes = raws.map((raw) => _toPlainText(raw, userName)).toList();
      final speakers = MessageFormatParser.parse(raws[activeIndex]).map((s) => s.speakerName).nonNulls;
      lines.add({
        'name': speakers.isEmpty ? primaryName : speakers.first,
        'is_user': false,
        'is_system': false,
        'send_date': turn.createdAt.toUtc().toIso8601String(),
        'mes': swipes[activeIndex],
        'swipe_id': activeIndex,
        'swipes': swipes,
        'extra': {
          _extraKey: {'user': userName, 'raw': raws},
        },
      });
    }
    return lines.map(jsonEncode).join('\n');
  }

  Future<String> exportText({required int sessionId, required String userName}) async {
    final session = await _requireSession(sessionId);
    final characters = await _characterRepo.getByPlot(session.plotId);
    final timeline = await _turnRepo.timelineOnce(sessionId);
    final blocks = <String>[];
    for (final message in PromptBuilder.visibleHistory(timeline.map((i) => i.message).toList())) {
      if (message.senderType == MessageSender.user) {
        blocks.add('$userName: ${message.content}');
        continue;
      }
      final raw = PromptBuilder.reconstructRawText(messages: [message], characters: characters);
      blocks.add(_toPlainText(raw, userName, alwaysLabel: true));
    }
    return blocks.join('\n\n');
  }

  /// [content]를 [plotId]의 새 대화방으로 만들고 그 id를 돌려준다. [currentSessionId]의
  /// 프로필/프리셋을 이어받고, 그 대화방은 지우지 않고 '이어하기' 목록으로 보관한다.
  /// 읽을 수 있는 메시지가 하나도 없으면 아무것도 바꾸지 않고 예외를 던진다.
  Future<int> importJsonl({
    required int plotId,
    required int currentSessionId,
    required String content,
  }) async {
    final rows = <Map<String, dynamic>>[];
    for (final line in const LineSplitter().convert(content.replaceFirst('﻿', ''))) {
      if (line.trim().isEmpty) continue;
      try {
        final decoded = jsonDecode(line);
        if (decoded is Map<String, dynamic>) rows.add(decoded);
      } on FormatException {
        throw ChatTransferException('SillyTavern 대화 파일(JSONL)이 아니에요.');
      }
    }
    final metadata = rows.isNotEmpty && rows.first['chat_metadata'] is Map
        ? rows.first['chat_metadata'] as Map
        : const {};
    final messages = rows.where(_isImportable).toList();
    if (messages.isEmpty) {
      throw ChatTransferException('이 파일에서 가져올 메시지를 찾지 못했어요.');
    }

    final current = await _requireSession(currentSessionId);
    final characters = await _characterRepo.getByPlot(plotId);
    final note = metadata['note_prompt'];
    final noteDepth = metadata['note_depth'];

    return _db.transaction(() async {
      await _sessionRepo.archive(currentSessionId);
      final sessionId = await _db.into(_db.chatSessions).insert(
            ChatSessionsCompanion.insert(
              plotId: plotId,
              conversationProfileId: Value(current.conversationProfileId),
              plotConversationProfileId: Value(current.plotConversationProfileId),
              presetId: Value(current.presetId),
              authorNote: Value(note is String ? note : ''),
              authorNoteDepth: noteDepth is num && noteDepth >= 0 ? Value(noteDepth.toInt()) : const Value.absent(),
            ),
          );

      // 화면은 작성 시각순으로 정렬하므로, 날짜가 없거나 뒤섞인 파일도 줄 순서가 유지되도록
      // 시각이 뒤로 가거나 현재를 넘지 않게 한다.
      final now = DateTime.now();
      var time = DateTime.fromMillisecondsSinceEpoch(0);
      for (final message in messages) {
        final parsed = parseSendDate(message['send_date']);
        if (parsed != null && parsed.isAfter(time)) time = parsed.isAfter(now) ? now : parsed;

        if (message['is_user'] == true) {
          await _db.into(_db.chatMessages).insert(
                ChatMessagesCompanion.insert(
                  sessionId: sessionId,
                  senderType: MessageSender.user,
                  content: message['mes'] as String,
                  createdAt: Value(time),
                ),
              );
          continue;
        }

        final versions = _versionsOf(message);
        final swipeId = message['swipe_id'];
        final turnId = await _db.into(_db.chatTurns).insert(
              ChatTurnsCompanion.insert(
                sessionId: sessionId,
                createdAt: Value(time),
                activeVersionIndex: Value(
                  versions.length > 1 && swipeId is num ? swipeId.toInt().clamp(0, versions.length - 1) : 0,
                ),
              ),
            );
        for (final (index, segments) in versions.indexed) {
          await _turnRepo.addVersionMessages(
            sessionId: sessionId,
            turnId: turnId,
            versionIndex: index,
            segments: segments,
            resolveCharacterId: (name) => _matchCharacter(characters, name)?.id,
          );
        }
      }
      return sessionId;
    });
  }

  Future<ChatSession> _requireSession(int sessionId) async {
    final session = await _sessionRepo.getById(sessionId);
    if (session == null) throw ChatTransferException('대화방을 찾을 수 없어요.');
    return session;
  }

  /// 안내문/코멘트 같은 SillyTavern 시스템 메시지는 뺀다. `/hide`로 숨긴 메시지도 is_system이
  /// true지만 extra.type이 없어서 구분된다.
  static bool _isImportable(Map<String, dynamic> row) {
    final mes = row['mes'];
    if (mes is! String || mes.trim().isEmpty) return false;
    final type = _extraOf(row)['type'];
    return type == 'narrator' || type == null || (row['is_system'] != true && type != 'comment');
  }

  static Map<dynamic, dynamic> _extraOf(Map<String, dynamic> row) =>
      row['extra'] is Map ? row['extra'] as Map : const {};

  /// 메시지의 스와이프들을 버전별 말풍선 목록으로 바꾼다. `mes`가 활성 스와이프의 최신
  /// 내용이므로(SillyTavern에서 고쳤을 수 있다) 그 자리는 `mes`로 덮어쓴다.
  static List<List<ParsedSpeechSegment>> _versionsOf(Map<String, dynamic> message) {
    final mes = message['mes'] as String;
    final rawSwipes = message['swipes'];
    final swipeId = message['swipe_id'];
    var texts = [mes];
    if (rawSwipes is List && swipeId is num && swipeId >= 0 && swipeId < rawSwipes.length) {
      texts = rawSwipes.map((s) => s.toString()).toList();
      texts[swipeId.toInt()] = mes;
      // 빈 스와이프가 있으면 번호가 어긋나므로 활성 스와이프만 가져온다.
      if (texts.any((t) => t.trim().isEmpty)) texts = [mes];
    }

    final extra = _extraOf(message);
    final own = extra[_extraKey];
    final ownRaws = own is Map && own['raw'] is List ? (own['raw'] as List).map((r) => r.toString()).toList() : null;
    final ownUser = own is Map ? own['user']?.toString() ?? '' : '';
    final name = message['name']?.toString().trim() ?? '';
    final isNarrator = extra['type'] == 'narrator' || name.isEmpty;

    return [
      for (final text in texts)
        // 이 앱에서 내보낸 뒤 고치지 않은 본문이면 원문에서 말풍선 구성을 그대로 되살린다.
        if (ownRaws?.where((raw) => _toPlainText(raw, ownUser) == text).firstOrNull case final raw?)
          MessageFormatParser.parse(raw)
        else
          [
            ParsedSpeechSegment(
              senderType: isNarrator ? MessageSender.narrator : MessageSender.character,
              speakerName: isNarrator ? null : name,
              content: text.trim(),
            ),
          ],
    ];
  }

  /// `@이름:` 원문을 사람이 읽는 본문으로 바꾼다. 말하는 캐릭터가 한 명뿐이면 이름표를
  /// 생략하고, 여러 명이거나 [alwaysLabel]이면 말풍선마다 이름을 붙인다.
  static String _toPlainText(String raw, String userName, {bool alwaysLabel = false}) {
    final segments = MessageFormatParser.parse(raw);
    final speakers = segments.map((s) => s.speakerName).nonNulls.toSet();
    final label = alwaysLabel || speakers.length > 1;
    return segments.map((segment) {
      final name = segment.speakerName;
      var text = segment.content.replaceAll('{{user}}', userName);
      if (name != null) text = text.replaceAll('{{char}}', name);
      text = KoreanJosaMacro.resolve(text);
      return label && name != null ? '$name: $text' : text;
    }).join('\n\n');
  }

  static Character? _matchCharacter(List<Character> characters, String speakerName) {
    final normalized = speakerName.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final c in characters) {
      if (c.name.trim().toLowerCase() == normalized) return c;
    }
    // 카드 이름은 가져올 때 10자로 잘리므로 포함 관계도 같은 캐릭터로 본다.
    for (final c in characters) {
      final name = c.name.trim().toLowerCase();
      if (name.isNotEmpty && (normalized.contains(name) || name.contains(normalized))) return c;
    }
    return null;
  }

  static final _humanizedDate =
      RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2}) ?@(\d{1,2})h ?(\d{1,2})m ?(\d{1,2})s');
  static final _meridiemDate =
      RegExp(r'^(\w+) (\d{1,2}), (\d{4}) (\d{1,2}):(\d{1,2}) ?(am|pm)', caseSensitive: false);
  static const _months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];

  /// SillyTavern이 버전마다 다르게 써온 send_date 형식들. 알 수 없으면 null.
  static DateTime? parseSendDate(dynamic value) {
    if (value is num) return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    if (value is! String) return null;
    final text = value.trim();
    if (RegExp(r'^\d{10,}$').hasMatch(text)) return DateTime.fromMillisecondsSinceEpoch(int.parse(text));

    final humanized = _humanizedDate.firstMatch(text);
    if (humanized != null) {
      final parts = [for (var i = 1; i <= 6; i++) int.parse(humanized.group(i)!)];
      return DateTime.utc(parts[0], parts[1], parts[2], parts[3], parts[4], parts[5]).toLocal();
    }
    final meridiem = _meridiemDate.firstMatch(text);
    if (meridiem != null) {
      final name = meridiem.group(1)!.toLowerCase();
      final month = name.length < 3 ? 0 : _months.indexOf(name.substring(0, 3)) + 1;
      if (month == 0) return null;
      final hour = int.parse(meridiem.group(4)!) % 12 + (meridiem.group(6)!.toLowerCase() == 'pm' ? 12 : 0);
      return DateTime(
        int.parse(meridiem.group(3)!),
        month,
        int.parse(meridiem.group(2)!),
        hour,
        int.parse(meridiem.group(5)!),
      );
    }
    return DateTime.tryParse(text)?.toLocal();
  }
}
