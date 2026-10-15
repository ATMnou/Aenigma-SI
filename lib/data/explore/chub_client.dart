import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../import/character_card_parser.dart';

/// Chub AI 공개 검색 API 클라이언트.
///
/// - 검색: `GET https://api.chub.ai/search?search={q}&first={n}[&cursor=...]`
/// - 상세: `GET https://api.chub.ai/api/characters/{fullPath}?full=true`
///
/// 공식 문서가 없는 비공개(사이트 프론트엔드가 쓰는) API라 응답 형태가 바뀔 수 있고,
/// 일부 지역(확인된 바로는 한국 IP)에서는 403으로 차단된다. 차단은 [ChubBlockedException]
/// 으로 따로 노출해 UI에서 안내문을 보여준다.
class ChubClient {
  ChubClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _host = 'https://api.chub.ai';

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final response = await _client.get(
      uri,
      headers: const {
        'Accept': 'application/json',
        'User-Agent': 'Mozilla/5.0 (compatible; MicroZed/1.0)',
      },
    );
    if (response.statusCode == 403) {
      throw ChubBlockedException();
    }
    if (response.statusCode != 200) {
      throw ChubException('HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw ChubException('unexpected response');
    }
    return decoded;
  }

  /// 캐릭터 검색. [cursor]는 다음 페이지를 가져올 때 쓴다(없으면 첫 페이지).
  Future<ChubSearchPage> search(String query, {int first = 30, String? cursor}) async {
    final params = <String, String>{
      'search': query,
      'first': '$first',
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
    };
    final decoded = await _getJson(Uri.parse('$_host/search').replace(queryParameters: params));
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw ChubException('unexpected search response');
    }
    final nodesRaw = data['nodes'];
    final nodes = <ChubCharacterSummary>[];
    if (nodesRaw is List) {
      for (final n in nodesRaw) {
        if (n is! Map<String, dynamic>) continue;
        final fullPath = (n['fullPath'] as String?) ?? '';
        final name = (n['name'] as String?) ?? '';
        if (fullPath.isEmpty || name.isEmpty) continue;
        nodes.add(ChubCharacterSummary(
          fullPath: fullPath,
          name: name,
          tagline: (n['tagline'] as String?) ?? (n['description'] as String?) ?? '',
          creator: _creatorOf(fullPath),
          starCount: (n['starCount'] as num?)?.toInt() ?? 0,
          nTokens: (n['nTokens'] as num?)?.toInt(),
          avatarUrl: (n['avatar_url'] as String?) ?? (n['max_res_url'] as String?) ?? '',
          tags: _stringList(n['topics'] ?? n['labels']),
        ));
      }
    }
    final nextCursor = data['cursor'];
    return ChubSearchPage(
      nodes: nodes,
      totalCount: (data['count'] as num?)?.toInt() ?? nodes.length,
      nextCursor: nextCursor is String && nextCursor.isNotEmpty ? nextCursor : null,
    );
  }

  /// 캐릭터 하나를 카드로 내려받는다. 정의(definition)와 아바타를 함께 가져온다.
  Future<ParsedCharacterCard> fetchCard(ChubCharacterSummary summary) async {
    final encodedPath = summary.fullPath.split('/').map(Uri.encodeComponent).join('/');
    final decoded = await _getJson(
      Uri.parse('$_host/api/characters/$encodedPath').replace(queryParameters: {'full': 'true'}),
    );
    final node = decoded['node'];
    if (node is! Map<String, dynamic>) {
      throw ChubException('character not found');
    }
    final definition = node['definition'];
    final def = definition is Map<String, dynamic> ? definition : const <String, dynamic>{};
    final tags = _stringList(node['tags']);
    if (tags.isEmpty) tags.addAll(summary.tags);

    final systemPrompt = _str(def, ['system_prompt']);
    final creatorNotes = _str(node, ['creator_notes', 'tagline']) ?? '';
    final avatarUrl = _str(node, ['avatar_url']) ?? summary.avatarUrl;
    final card = ParsedCharacterCard(
      name: (_str(node, ['name']) ?? '').trim(),
      description: (_str(node, ['description']) ?? '').trim(),
      personality: (_str(def, ['personality']) ?? '').trim(),
      scenario: (_str(def, ['scenario']) ?? '').trim(),
      firstMessage: (_str(def, ['first_message', 'first_mes', 'greeting']) ?? '').trim(),
      alternateGreetings: _stringList(def['alternate_greetings']),
      exampleDialogue: (_str(def, ['example_dialogs', 'mes_example']) ?? '').trim(),
      creatorNotes: (systemPrompt ?? '').isEmpty
          ? creatorNotes
          // Chub의 system_prompt는 카드 규격에 없는 필드라, 지워지지 않게 제작자 노트에 붙인다.
          : '${creatorNotes.isEmpty ? '' : '$creatorNotes\n\n'}[system_prompt]\n$systemPrompt',
      tags: tags,
      avatarBytes: await _downloadAvatar(avatarUrl),
      loreEntries: const [],
    );
    if (card.name.isEmpty) {
      throw ChubException('character has no name');
    }
    return card;
  }

  String? _str(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v is String && v.isNotEmpty) return v;
    }
    return null;
  }

  List<String> _stringList(Object? raw) {
    if (raw is! List) return [];
    return raw
        .map((e) => e is String ? e : e.toString())
        .where((s) => s.trim().isNotEmpty)
        .toList();
  }

  String _creatorOf(String fullPath) {
    final i = fullPath.indexOf('/');
    return i > 0 ? fullPath.substring(0, i) : '';
  }

  Future<Uint8List?> _downloadAvatar(String? url) async {
    if (url == null || url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return null;
    try {
      final response = await _client.get(uri, headers: const {
        'User-Agent': 'Mozilla/5.0 (compatible; MicroZed/1.0)',
      });
      if (response.statusCode != 200) return null;
      return response.bodyBytes;
    } catch (_) {
      return null;
    }
  }
}

class ChubSearchPage {
  const ChubSearchPage({
    required this.nodes,
    required this.totalCount,
    this.nextCursor,
  });

  final List<ChubCharacterSummary> nodes;
  final int totalCount;
  final String? nextCursor;
}

class ChubCharacterSummary {
  const ChubCharacterSummary({
    required this.fullPath,
    required this.name,
    required this.tagline,
    required this.creator,
    required this.starCount,
    this.nTokens,
    this.avatarUrl = '',
    this.tags = const [],
  });

  final String fullPath;
  final String name;
  final String tagline;
  final String creator;
  final int starCount;
  final int? nTokens;
  final String avatarUrl;
  final List<String> tags;
}

class ChubException implements Exception {
  ChubException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Chub AI의 지역 차단(한국 IP 등)으로 403을 받았을 때.
class ChubBlockedException extends ChubException {
  ChubBlockedException() : super('blocked by Chub AI');
}
