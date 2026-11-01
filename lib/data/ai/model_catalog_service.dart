import 'dart:convert';

import 'package:http/http.dart' as http;

/// OpenAI 호환 `/models`에서 가져온 모델 한 개의 요약 정보.
class FetchedModelInfo {
  const FetchedModelInfo({
    required this.id,
    this.contextLength,
    this.supportedParameters = const [],
  });

  final String id;
  final int? contextLength;
  final List<String> supportedParameters;

  /// `/models` 메타데이터(OpenRouter의 `supported_parameters` 등)로 판단한
  /// 추론(reasoning) 파라미터 지원 여부. 메타데이터가 없으면 null(알 수 없음).
  bool? get reasoningSupported {
    if (supportedParameters.isEmpty) return null;
    final lowered = supportedParameters.map((e) => e.toLowerCase()).toSet();
    if (lowered.contains('reasoning') ||
        lowered.contains('reasoning_effort') ||
        lowered.contains('reasoning_effort_option') ||
        lowered.contains('include_reasoning') ||
        lowered.contains('reasoning_max_tokens')) {
      return true;
    }
    // supported_parameters가 있는데 reasoning 관련 키가 하나도 없으면 미지원으로 본다.
    return false;
  }
}

/// AI 프리셋 편집 화면의 모델명 자동완성 + Reasoning effort 자동 감지에 쓰는
/// OpenAI 호환 `/models` 조회기.
///
/// OpenAI 형식(`{data:[{id}]}`)과 OpenRouter 확장(`supported_parameters`,
/// `context_length`/`top_provider.context_length` 등)을 모두 읽는다.
/// API 키가 있으면 `Authorization: Bearer`로 보내고, 없어도 공개 엔드포인트면
/// 목록을 가져올 수 있다.
class ModelCatalogService {
  ModelCatalogService({http.Client? httpClient}) : _client = httpClient ?? http.Client();

  final http.Client _client;

  Future<List<FetchedModelInfo>> fetchModels({
    required String baseUrl,
    String? apiKey,
  }) async {
    final trimmed = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    final uri = Uri.parse('$trimmed/models');
    final response = await _client.get(
      uri,
      headers: {
        if (apiKey != null && apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
      },
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('모델 목록을 가져오지 못했어요 (${response.statusCode})');
    }
    final decoded = jsonDecode(response.body);
    final List<dynamic> data;
    if (decoded is Map<String, dynamic>) {
      data = (decoded['data'] as List<dynamic>? ?? const []);
    } else if (decoded is List) {
      data = decoded;
    } else {
      throw const FormatException('모델 목록 형식을 알 수 없어요.');
    }
    final models = <FetchedModelInfo>[];
    for (final entry in data) {
      if (entry is! Map<String, dynamic>) continue;
      final id = (entry['id'] ?? entry['name'])?.toString().trim() ?? '';
      if (id.isEmpty) continue;
      int? contextLength;
      final rawContext = entry['context_length'] ?? entry['context_window'];
      if (rawContext is num) {
        contextLength = rawContext.toInt();
      } else {
        final topProvider = entry['top_provider'] as Map<String, dynamic>?;
        final providerContext = topProvider?['context_length'];
        if (providerContext is num) contextLength = providerContext.toInt();
      }
      final supported = <String>[];
      final rawParams = entry['supported_parameters'];
      if (rawParams is List) {
        for (final p in rawParams) {
          final s = p?.toString().trim() ?? '';
          if (s.isNotEmpty) supported.add(s);
        }
      }
      models.add(FetchedModelInfo(id: id, contextLength: contextLength, supportedParameters: supported));
    }
    models.sort((a, b) => a.id.compareTo(b.id));
    if (models.isEmpty) throw const FormatException('모델 목록이 비어 있어요.');
    return models;
  }
}
