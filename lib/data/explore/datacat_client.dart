import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../import/character_card_parser.dart';
import '../secure/local_file_store.dart';

/// Datacat(datacat.run) 공개 캐릭터 카드 검색/내려받기 클라이언트.
///
/// - 인증: 기기별 익명 토큰(`anon_<hex>_<base36>`)으로 `POST /api/liberator/identify`
///   를 호출하면 세션 토큰이 발급된다. 둘 다 앱 로컬에 보관해 재사용하고,
///   세션이 만료되면(401) 자동으로 재발급한다.
/// - 검색: `GET /api/characters/recent-public?search=&limit=&offset=`
/// - 카드: `GET /api/characters/{id}` → `character.chara_card_v2_json`
///   (SillyTavern V2 규격 그대로라 기존 [CharacterCardParser]로 바로 파싱된다)
class DatacatClient {
  DatacatClient({http.Client? client, LocalFileStore? tokenStore})
      : _client = client ?? http.Client(),
        _tokenStore = tokenStore ?? LocalFileStore();

  final http.Client _client;
  final LocalFileStore _tokenStore;

  static const _host = 'https://datacat.run';
  static const _deviceTokenKey = 'datacat_device_token';
  static const _sessionTokenKey = 'datacat_session_token';

  String? _deviceToken;
  String? _sessionToken;

  Map<String, String> _headers({String? sessionToken}) {
    final headers = {
      'Accept': 'application/json',
      'User-Agent': 'Mozilla/5.0 (compatible; MicroZed/1.0)',
    };
    final token = sessionToken;
    if (token != null) headers['X-Session-Token'] = token;
    return headers;
  }

  Future<Map<String, dynamic>> _getJson(Uri uri, {String? sessionToken}) async {
    final response = await _client
        .get(uri, headers: _headers(sessionToken: sessionToken))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode == 401) {
      throw const DatacatSessionExpiredException();
    }
    if (response.statusCode != 200) {
      throw DatacatException('HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw DatacatException('unexpected response');
    }
    return decoded;
  }

  /// 세션 토큰을 확보해 반환한다. 캐시돼 있으면 재사용하고, 없으면 기기 토큰을
  /// 만들어(없으면 새로 생성해 보관) 익명 세션을 발급받는다.
  Future<String> _ensureSessionToken() async {
    _sessionToken ??= await _tokenStore.read(_sessionTokenKey);
    if (_sessionToken != null) return _sessionToken!;
    _deviceToken ??= await _tokenStore.read(_deviceTokenKey);
    _deviceToken ??= _generateDeviceToken();
    await _tokenStore.write(_deviceTokenKey, _deviceToken!);

    final response = await _client
        .post(
          Uri.parse('$_host/api/liberator/identify'),
          headers: {
            ..._headers(),
            'X-Device-Token': _deviceToken!,
            'Content-Type': 'application/json',
          },
          body: '{}',
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw DatacatException('HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final token = decoded is Map<String, dynamic> ? decoded['sessionToken'] : null;
    if (token is! String || token.isEmpty) {
      throw DatacatException('no session token');
    }
    _sessionToken = token;
    await _tokenStore.write(_sessionTokenKey, token);
    return token;
  }

  /// 캐시된 세션으로 401이 나면 재발급 후 한 번 다시 시도한다.
  Future<Map<String, dynamic>> _getJsonWithSession(Uri uri) async {
    final token = await _ensureSessionToken();
    try {
      return await _getJson(uri, sessionToken: token);
    } on DatacatSessionExpiredException {
      _sessionToken = null;
      await _tokenStore.delete(_sessionTokenKey);
      final fresh = await _ensureSessionToken();
      return _getJson(uri, sessionToken: fresh);
    }
  }

  /// 공개 캐릭터 검색/탐색. [query]가 비으면 최근 공개 캐릭터 목록.
  Future<DatacatSearchPage> search(String query, {int limit = 30, int offset = 0}) async {
    final params = <String, String>{
      'limit': '$limit',
      'offset': '$offset',
      'summary': '1',
      'skipCount': '1',
      if (query.trim().isNotEmpty) 'search': query.trim(),
    };
    final decoded = await _getJsonWithSession(
      Uri.parse('$_host/api/characters/recent-public').replace(queryParameters: params),
    );
    final nodes = decoded['characters'];
    final results = <DatacatCharacterSummary>[];
    if (nodes is List) {
      for (final n in nodes) {
        if (n is! Map<String, dynamic>) continue;
        final id = (n['characterId'] ?? n['character_id'])?.toString() ?? '';
        final name = (n['name'] ?? '').toString().trim();
        if (id.isEmpty || name.isEmpty) continue;
        results.add(DatacatCharacterSummary(
          characterId: id,
          name: name,
          tagline: (n['description'] ?? n['rawDescription'] ?? '').toString(),
          creator: (n['creatorName'] ?? n['creator_name'] ?? '').toString(),
          avatarUrl: (n['avatarDisplayUrl'] ?? n['avatar_display_url'] ?? n['avatar'] ?? '')
              .toString(),
          isNsfw: n['isNsfw'] == true || n['is_nsfw'] == true,
        ));
      }
    }
    return DatacatSearchPage(
      nodes: results,
      hasMore: decoded['hasMore'] == true,
    );
  }

  /// 캐릭터 카드(V2 JSON)와 아바타를 내려받아 [ParsedCharacterCard]로 만든다.
  Future<ParsedCharacterCard> fetchCard(DatacatCharacterSummary summary) async {
    final encodedId = Uri.encodeComponent(summary.characterId);
    final decoded = await _getJsonWithSession(Uri.parse('$_host/api/characters/$encodedId'));
    final character = decoded['character'];
    if (character is! Map<String, dynamic>) {
      throw DatacatException('character not found');
    }
    final card = character['chara_card_v2_json'];
    if (card is! Map<String, dynamic>) {
      throw DatacatException('card data is missing');
    }
    final avatarUrl = (character['avatarDisplayUrl'] ?? character['avatar_display_url'] ??
            character['avatar'] ??
            '')
        .toString();
    return CharacterCardParser.parseJson(
      card,
      avatarBytes: await _downloadBytes(avatarUrl),
    );
  }

  Future<Uint8List?> _downloadBytes(String url) async {
    if (url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return null;
    try {
      final response = await _client.get(uri, headers: const {
        'User-Agent': 'Mozilla/5.0 (compatible; MicroZed/1.0)',
      }).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return null;
      return response.bodyBytes;
    } catch (_) {
      return null;
    }
  }

  /// datacat 웹앱과 같은 형식의 기기 토큰: `anon_<32hex>_<base36 타임스탬프>`.
  static String _generateDeviceToken() {
    final random = Random.secure();
    final hex = List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'))
        .join();
    return 'anon_${hex}_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}';
  }
}

class DatacatSearchPage {
  const DatacatSearchPage({required this.nodes, required this.hasMore});

  final List<DatacatCharacterSummary> nodes;
  final bool hasMore;
}

class DatacatCharacterSummary {
  const DatacatCharacterSummary({
    required this.characterId,
    required this.name,
    required this.tagline,
    required this.creator,
    required this.avatarUrl,
    required this.isNsfw,
  });

  final String characterId;
  final String name;
  final String tagline;
  final String creator;
  final String avatarUrl;
  final bool isNsfw;
}

class DatacatException implements Exception {
  DatacatException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DatacatSessionExpiredException implements Exception {
  const DatacatSessionExpiredException();
}
