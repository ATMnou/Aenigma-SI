import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:microzed/data/explore/datacat_client.dart';
import 'package:microzed/data/secure/local_file_store.dart';

http.Response _json(Object body, {int status = 200}) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

void main() {
  test('세션 발급 → 검색 → V2 카드 파싱까지 동작한다', () async {
    var identifyCalls = 0;
    Uint8List? downloadedAvatar;
    final client = DatacatClient(
      client: MockClient((request) async {
        final url = request.url.toString();
        if (url.endsWith('/api/liberator/identify')) {
          identifyCalls++;
          expect(request.headers['X-Device-Token'], startsWith('anon_'));
          return _json({
            'success': true,
            'sessionToken': 'st-abc123',
            'user': {'userType': 'anonymous'},
          });
        }
        if (url.contains('/api/characters/recent-public')) {
          expect(request.headers['X-Session-Token'], 'st-abc123');
          return _json({
            'success': true,
            'hasMore': true,
            'characters': [
              {
                'characterId': 'cid-1',
                'name': 'König',
                'description': 'lazy soldier',
                'creatorName': 'maker',
                'avatarDisplayUrl': 'https://media.datacat.run/avatar.png',
                'isNsfw': true,
              },
            ],
          });
        }
        if (url.contains('/api/characters/cid-1')) {
          return _json({
            'success': true,
            'character': {
              'chara_card_v2_json': {
                'spec': 'chara_card_v2',
                'spec_version': '2.0',
                'data': {
                  'name': 'König',
                  'description': 'tall sniper',
                  'personality': 'lazy',
                  'scenario': 'alps',
                  'first_mes': 'Hallo.',
                  'alternate_greetings': <String>[],
                  'creator_notes': 'note',
                },
              },
              'avatarDisplayUrl': 'https://media.datacat.run/avatar.png',
            },
          });
        }
        if (url == 'https://media.datacat.run/avatar.png') {
          downloadedAvatar = Uint8List.fromList([137, 80, 78, 71]);
          return http.Response.bytes(downloadedAvatar!, 200);
        }
        return _json({'success': false}, status: 404);
      }),
      tokenStore: _MemoryTokenStore(),
    );

    final page = await client.search('konig');
    expect(identifyCalls, 1);
    expect(page.nodes, hasLength(1));
    expect(page.nodes.single.name, 'König');
    expect(page.hasMore, isTrue);

    final card = await client.fetchCard(page.nodes.single);
    expect(card.name, 'König');
    expect(card.description, 'tall sniper');
    expect(card.firstMessage, 'Hallo.');
    expect(card.avatarBytes, isNotNull);
    expect(downloadedAvatar, isNotNull);
  });

  test('세션이 만료되면(401) 재발급 후 한 번 다시 시도한다', () async {
    var identifyCalls = 0;
    final client = DatacatClient(
      client: MockClient((request) async {
        final url = request.url.toString();
        if (url.endsWith('/api/liberator/identify')) {
          identifyCalls++;
          return _json({'success': true, 'sessionToken': 'st-$identifyCalls'});
        }
        if (url.contains('/api/characters/recent-public')) {
          // 캐시된 만료 세션은 401, 재발급된 세션은 성공.
          if (request.headers['X-Session-Token'] == 'st-expired') {
            return _json({'success': false, 'error': 'expired'}, status: 401);
          }
          return _json({
            'success': true,
            'hasMore': false,
            'characters': <Map<String, dynamic>>[],
          });
        }
        return _json({'success': false}, status: 404);
      }),
      // 캐시된 세션(st-1)이 있는 상태에서 시작.
      tokenStore: _MemoryTokenStore(initial: {
        'datacat_device_token': 'anon_test_token',
        'datacat_session_token': 'st-expired',
      }),
    );

    final page = await client.search('');
    expect(identifyCalls, 1); // 캐시 세션 사용 → 401 → 재발급 1회
    expect(page.nodes, isEmpty);
    expect(page.hasMore, isFalse);
  });
}

class _MemoryTokenStore extends LocalFileStore {
  _MemoryTokenStore({Map<String, String> initial = const {}}) : _map = {...initial};

  final Map<String, String> _map;

  @override
  Future<void> write(String key, String value) async => _map[key] = value;

  @override
  Future<String?> read(String key) async => _map[key];

  @override
  Future<void> delete(String key) async => _map.remove(key);
}
