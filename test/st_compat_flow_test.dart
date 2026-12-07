import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:microzed/data/ai/ai_chat_service.dart';
import 'package:microzed/data/ai/anthropic_client.dart';
import 'package:microzed/data/ai/openai_compatible_client.dart';
import 'package:microzed/data/chat_transfer/chat_transfer_service.dart';
import 'package:microzed/data/db/database.dart';
import 'package:microzed/data/export/plot_card_exporter.dart';
import 'package:microzed/data/export/plot_data_exporter.dart';
import 'package:microzed/data/import/character_card_parser.dart';
import 'package:microzed/data/import/plot_data_importer.dart';
import 'package:microzed/data/import/plot_import_service.dart';
import 'package:microzed/data/repositories/ai_preset_repository.dart';
import 'package:microzed/data/repositories/chat_memory_repository.dart';
import 'package:microzed/data/repositories/chat_message_repository.dart';
import 'package:microzed/data/repositories/chat_session_repository.dart';
import 'package:microzed/data/repositories/chat_turn_repository.dart';
import 'package:microzed/data/repositories/plot_repository.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this._path);

  final String _path;

  @override
  Future<String?> getApplicationSupportPath() async => _path;
}

/// SillyTavern 카드 하나에 지침/로어북 조건을 모두 담은 예시.
final _card = {
  'spec': 'chara_card_v2',
  'spec_version': '2.0',
  'data': {
    'name': '루나',
    'description': '{{char}}는 마법사다.',
    'scenario': '{{char}}의 탑',
    'first_mes': '어서 와.',
    'system_prompt': '{{original}}\n{{char}}답게 말해.',
    'post_history_instructions': '짧게 답해.',
    'extensions': {
      'depth_prompt': {'prompt': '{{char}}는 졸리다.', 'depth': 1, 'role': 'system'},
    },
    'character_book': {
      'name': '세계',
      'scan_depth': 2,
      'entries': [
        {'keys': <String>[], 'content': '항상 로어', 'enabled': true, 'constant': true, 'insertion_order': 200},
        {'keys': ['탑'], 'content': '탑 로어', 'enabled': true, 'insertion_order': 10},
        {'keys': ['탑'], 'content': '꺼진 로어', 'enabled': false, 'insertion_order': 20},
      ],
    },
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late Directory dir;
  late List<Map<String, dynamic>> requests;
  late String Function(Map<String, dynamic> body) reply;
  late AiChatService service;
  late int plotId;
  late int sessionId;

  Future<AiPreset> addPreset({
    int? contextLength,
    AiEndpointFormat format = AiEndpointFormat.openAiCompatible,
  }) async {
    final repo = AiPresetRepository(db);
    final id = await repo.upsert(
      name: 'p',
      description: '',
      baseUrl: 'https://example.test/v1',
      modelName: 'm',
      apiKey: 'key',
      contextLength: contextLength,
      minP: 0.05,
      repetitionPenalty: 1.1,
      seed: 7,
      stopSequences: '유저:',
      endpointFormat: format,
    );
    return (await repo.getById(id))!;
  }

  Future<void> say(String text) =>
      ChatMessageRepository(db).send(sessionId: sessionId, senderType: MessageSender.user, content: text);

  Future<void> generate(AiPreset preset) => service.generateReply(
        sessionId: sessionId,
        plotId: plotId,
        preset: preset,
        userProfileName: '민준',
        onDelta: (_) {},
      );

  List<String> contentsOf(Map<String, dynamic> body) =>
      (body['messages'] as List).map((m) => m['content'] as String).toList();

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('microzed_flow_');
    PathProviderPlatform.instance = _FakePathProviderPlatform(dir.path);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    requests = [];
    reply = (_) => '@루나: 응.';
    final client = MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      requests.add(body);
      final delta = request.url.path.endsWith('/messages')
          ? {
              'type': 'content_block_delta',
              'delta': {'type': 'text_delta', 'text': reply(body)},
            }
          : {
              'choices': [
                {
                  'delta': {'content': reply(body)},
                },
              ],
            };
      return http.Response.bytes(utf8.encode('data: ${jsonEncode(delta)}\n\n'), 200);
    });
    service = AiChatService(
      db: db,
      client: OpenAiCompatibleClient(httpClient: client),
      anthropicClient: AnthropicClient(httpClient: client),
    );
    final imported = await PlotImportService(db).importAsNewPlot(CharacterCardParser.parseJson(_card));
    plotId = imported.plotId;
    sessionId = await ChatSessionRepository(db).createSession(plotId: plotId);
  });

  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  test('카드 지침, 로어북, 작가 노트, 샘플러가 실제 요청에 실린다', () async {
    await ChatSessionRepository(db).setAuthorNote(sessionId, note: '비 오는 밤', depth: 0);
    await say('탑이 높네');
    await generate(await addPreset());

    final body = requests.single;
    expect(body['min_p'], 0.05);
    expect(body['repetition_penalty'], 1.1);
    expect(body['seed'], 7);
    expect(body['stop'], ['유저:']);

    final contents = contentsOf(body);
    expect(contents.first, contains('루나의 탑'));
    expect(contents.first, contains('[플롯 지침]\n루나답게 말해.'));
    expect(contents.first, contains('탑 로어\n\n항상 로어'));
    expect(contents.first, isNot(contains('꺼진 로어')));
    expect(contents.skip(1), ['@루나: 어서 와.', '루나는 졸리다.', '탑이 높네', '비 오는 밤', '짧게 답해.']);
  });

  test('로어북 스캔 깊이를 넘긴 언급은 활성화되지 않는다', () async {
    for (final text in ['탑이 높네', '그래', '좋아']) {
      await say(text);
    }
    await generate(await addPreset());
    expect(contentsOf(requests.single).first, isNot(contains('탑 로어')));
    expect(contentsOf(requests.single).first, contains('항상 로어'));
  });

  test('Anthropic 요청의 messages에는 system 역할이 남지 않는다', () async {
    await say('안녕');
    await generate(await addPreset(format: AiEndpointFormat.anthropic));
    final body = requests.single;
    expect((body['messages'] as List).map((m) => m['role']), isNot(contains('system')));
    expect(body['system'], contains('루나답게 말해.'));
    expect(contentsOf(body).last, contains('짧게 답해.'));
    expect(body['stop_sequences'], ['유저:']);
  });

  test('이어쓰기는 새 버전을 만들지 않고 같은 말풍선에 이어 붙인다', () async {
    final preset = await addPreset();
    await say('안녕');
    reply = (_) => '@루나: 반가';
    await generate(preset);
    reply = (_) => '워.\n\n@: *문이 닫힌다*';
    final turnRepo = ChatTurnRepository(db);
    final turnId = (await turnRepo.timelineOnce(sessionId)).last.turn!.id;
    final previews = <String>[];
    await service.continueReply(
      sessionId: sessionId,
      plotId: plotId,
      preset: preset,
      userProfileName: '민준',
      turnId: turnId,
      onDelta: previews.add,
    );
    expect(previews.last, startsWith('@루나: 반가워.'));
    final timeline = await turnRepo.timelineOnce(sessionId);
    expect(timeline.skip(2).map((i) => i.message.content), ['반가워.', '*문이 닫힌다*']);
    expect(timeline.last.versionCount, 1);
  });

  test('직접 고친 기억은 자동 요약이 덮어쓰지 않고, 다시 만들기로만 초기화된다', () async {
    final preset = await addPreset(contextLength: 2);
    final memoryRepo = ChatMemoryRepository(db);
    var summaryCount = 0;
    reply = (body) => contentsOf(body).first.contains('요약하는 도우미') ? '요약${++summaryCount}' : '@루나: 응.';

    await say('하나');
    await say('둘');
    await generate(preset);
    expect((await memoryRepo.getForSession(sessionId))!.summaryText, '요약1');

    await memoryRepo.savePinned(sessionId, '직접 쓴 기억');
    requests.clear();
    await say('셋');
    await generate(preset);
    // 이미 고친 범위(첫 인사)는 다시 요약하지 않는다.
    expect(contentsOf(requests.first).last, isNot(contains('어서 와')));
    expect(contentsOf(requests.first).last, contains('하나'));
    expect(contentsOf(requests.last), contains('이전 대화 요약:\n직접 쓴 기억\n\n요약2'));

    final rebuilt = await service.regenerateMemory(
      sessionId: sessionId,
      plotId: plotId,
      preset: preset,
      userProfileName: '민준',
    );
    expect(rebuilt, '요약3');
    final memory = (await memoryRepo.getForSession(sessionId))!;
    expect(memory.summaryText, '요약3');
    expect(memory.pinnedText, isNull);
  });

  test('카드와 .mzplot으로 내보내도 지침과 로어북 조건이 유지된다', () async {
    final card = CharacterCardParser.parsePng(await PlotCardExporter(db).exportPlot(plotId));
    expect(card.instructions.postHistoryInstructions, '짧게 답해.');
    expect(card.instructions.depthPrompt, '루나는 졸리다.');
    expect(card.instructions.depthPromptDepth, 1);
    expect(card.loreEntries.map((e) => e.options.isConstant), [true, false, false]);
    expect(card.loreEntries.map((e) => e.options.enabled), [true, true, false]);
    expect(card.loreEntries.map((e) => e.options.insertionOrder), [200, 10, 20]);
    expect(card.loreEntries.first.options.scanDepth, 2);

    final bytes = await PlotDataExporter(db).exportPlot(plotId);
    final copy = await PlotDataImporter(db).importFromBytes(bytes);
    final plot = (await PlotRepository(db).getById(copy.plotId))!;
    expect(plot.postHistoryInstructions, '짧게 답해.');
    expect(plot.depthPromptDepth, 1);
    final entries = await db.select(db.lorebookEntries).get();
    expect(entries, hasLength(6));
    expect(entries.skip(3).map((e) => e.enabled), [true, true, false]);
  });

  test('대화를 JSONL로 내보냈다가 가져오면 말풍선과 버전이 그대로 돌아온다', () async {
    final preset = await addPreset();
    await ChatSessionRepository(db).setAuthorNote(sessionId, note: '비 오는 밤', depth: 2);
    await say('안녕');
    reply = (_) => '@루나: {{user}}[이;가] 왔네.\n\n@: *정적*\n\n@고양이: 야옹.';
    await generate(preset);
    final turnRepo = ChatTurnRepository(db);
    final turnId = (await turnRepo.timelineOnce(sessionId)).last.turn!.id;
    reply = (_) => '@루나: 두 번째.';
    await service.retryReply(
      sessionId: sessionId,
      plotId: plotId,
      preset: preset,
      userProfileName: '민준',
      turnId: turnId,
      onDelta: (_) {},
    );
    await turnRepo.setActiveVersion(turnId, 0);

    final transfer = ChatTransferService(db);
    final jsonl = await transfer.exportJsonl(sessionId: sessionId, userName: '민준');
    final lines = const LineSplitter().convert(jsonl).map((l) => jsonDecode(l) as Map<String, dynamic>).toList();
    expect(lines, hasLength(4));
    expect(lines.last['mes'], '루나: 민준이 왔네.\n\n*정적*\n\n고양이: 야옹.');
    expect(lines.last['swipes'], hasLength(2));

    final before = await turnRepo.timelineOnce(sessionId);
    final newId = await transfer.importJsonl(plotId: plotId, currentSessionId: sessionId, content: jsonl);
    final after = await turnRepo.timelineOnce(newId);
    List<Object?> shape(List<ChatTimelineItem> items) => [
          for (final i in items)
            (i.message.senderType, i.message.characterId, i.message.speakerNameOverride, i.message.content, i.versionCount),
        ];
    expect(shape(after), shape(before));

    final sessions = ChatSessionRepository(db);
    expect((await sessions.getById(sessionId))!.archivedAt, isNotNull);
    final session = (await sessions.getById(newId))!;
    expect(session.archivedAt, isNull);
    expect(session.authorNote, '비 오는 밤');
    expect(session.authorNoteDepth, 2);

    expect(await transfer.exportText(sessionId: newId, userName: '민준'), contains('민준: 안녕\n\n루나: 민준이 왔네.'));
  });

  test('SillyTavern에서 만든 대화를 줄 순서대로 가져오고, 잘못된 파일이면 아무것도 바꾸지 않는다', () async {
    final transfer = ChatTransferService(db);
    final jsonl = [
      {'user_name': 'unused', 'character_name': 'unused', 'chat_metadata': <String, dynamic>{}},
      {'name': 'Luna', 'is_user': false, 'send_date': 'June 19, 2023 2:20pm', 'mes': 'Hi', 'swipe_id': 1, 'swipes': ['Yo', 'old']},
      {'name': '민준', 'is_user': true, 'mes': '날짜 없음'},
      {'name': '루나', 'is_user': false, 'is_system': true, 'send_date': 'June 1, 2020 2:20pm', 'mes': '숨긴 메시지', 'extra': <String, dynamic>{}},
      {'name': 'System', 'is_user': false, 'is_system': true, 'mes': '도움말', 'extra': {'type': 'help'}},
      {'name': 'System', 'is_user': false, 'mes': '밤이 됐다', 'extra': {'type': 'narrator'}},
    ].map(jsonEncode).join('\r\n');
    final newId = await transfer.importJsonl(plotId: plotId, currentSessionId: sessionId, content: jsonl);
    final timeline = await ChatTurnRepository(db).timelineOnce(newId);
    expect(timeline.map((i) => i.message.content), ['Hi', '날짜 없음', '숨긴 메시지', '밤이 됐다']);
    expect(timeline.first.versionCount, 2);
    expect(timeline.first.message.speakerNameOverride, 'Luna');
    expect(timeline[2].message.characterId, isNotNull);
    expect(timeline.last.message.senderType, MessageSender.narrator);

    await expectLater(
      transfer.importJsonl(plotId: plotId, currentSessionId: newId, content: 'not json'),
      throwsA(isA<ChatTransferException>()),
    );
    expect((await ChatSessionRepository(db).getById(newId))!.archivedAt, isNull);
  });
}
