import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:microzed/data/ai/model_catalog_service.dart';

void main() {
  test('parses OpenAI-style model lists', () async {
    final client = MockClient((request) async {
      expect(request.url.toString(), 'https://api.example.com/v1/models');
      return http.Response(
        jsonEncode({
          'data': [
            {'id': 'model-b'},
            {'id': 'model-a'},
          ],
        }),
        200,
      );
    });
    final service = ModelCatalogService(httpClient: client);
    final models = await service.fetchModels(baseUrl: 'https://api.example.com/v1/');
    expect(models.map((m) => m.id).toList(), ['model-a', 'model-b']);
    expect(models.first.reasoningSupported, isNull);
  });

  test('reads OpenRouter-style reasoning metadata and context length', () async {
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'data': [
            {
              'id': 'moonshotai/kimi-k3-thinking',
              'context_length': 262144,
              'supported_parameters': ['temperature', 'reasoning', 'include_reasoning'],
            },
            {
              'id': 'plain/chat-model',
              'supported_parameters': ['temperature', 'top_p'],
            },
          ],
        }),
        200,
      );
    });
    final service = ModelCatalogService(httpClient: client);
    final models = await service.fetchModels(baseUrl: 'https://openrouter.ai/api/v1');
    final thinking = models.firstWhere((m) => m.id.contains('kimi'));
    expect(thinking.contextLength, 262144);
    expect(thinking.reasoningSupported, true);
    final plain = models.firstWhere((m) => m.id.contains('plain'));
    expect(plain.reasoningSupported, false);
  });

  test('throws on HTTP errors', () async {
    final client = MockClient((_) async => http.Response('unauthorized', 401));
    final service = ModelCatalogService(httpClient: client);
    expect(
      () => service.fetchModels(baseUrl: 'https://api.example.com/v1'),
      throwsException,
    );
  });
}
