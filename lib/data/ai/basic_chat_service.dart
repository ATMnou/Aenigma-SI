import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../db/database.dart';
import '../secure/api_key_store.dart';
import 'anthropic_client.dart';
import 'context_budget.dart';
import 'openai_compatible_client.dart';
import 'refusal_detector.dart';

/// 기본(범용 AI 대화)용 경량 오케스트레이터. 롤플레이용 [AiChatService]의 장문
/// 시스템 프롬프트 템플릿 없이, 세션별 Instructions 문자열을 그대로 시스템
/// 메시지로 쓴다(비어 있으면 시스템 메시지 없이 히스토리만 보낸다).
/// 첨부는 이미지(비전 지원 프리셋에서 마지막 이미지만)와 문서 추출 텍스트를
/// 함께 보낸다. 세션/메시지 저장은 호출부(화면)가 담당한다.
class BasicChatService {
  BasicChatService({OpenAiCompatibleClient? client, AnthropicClient? anthropicClient})
      : _client = client ?? OpenAiCompatibleClient(),
        _anthropicClient = anthropicClient ?? AnthropicClient(),
        _apiKeyStore = ApiKeyStore();

  final OpenAiCompatibleClient _client;
  final AnthropicClient _anthropicClient;
  final ApiKeyStore _apiKeyStore;

  /// [instructions]는 세션별 Instructions. 비어 있으면 시스템 메시지 없이 보낸다.
  Stream<String> streamReply({
    required AiPreset preset,
    required String instructions,
    required List<BasicMessage> history,
  }) async* {
    final apiKey = await _apiKeyStore.read(preset.id);
    if (apiKey == null || apiKey.isEmpty) {
      throw StateError('선택한 프리셋에 API 키가 설정되어 있지 않아요.');
    }
    final trimmedInstructions = instructions.trim();

    String? prefill;
    if (preset.reasoningPrefillEnabled && preset.reasoningPrefillText.trim().isNotEmpty) {
      prefill = preset.reasoningPrefillText.trim();
    }
    // 이 대화들은 예전부터 전체를 보내왔으므로 개수 제한은 두지 않고 토큰 상한만 적용한다.
    final recent = history.sublist(preset.droppedMessageCount(
      history.map((m) => '${m.content}\n${m.attachmentText ?? ''}').toList(),
      reservedTokens: estimateTokens(instructions),
      useMessageLimit: false,
    ));
    final attempts = preset.autoRetryOnRefusal ? preset.refusalMaxRetries.clamp(1, 5) + 1 : 1;

    if (preset.endpointFormat == AiEndpointFormat.anthropic) {
      final messages = recent.map(_toAnthropicMessage).toList();
      if (prefill != null) messages.add({'role': 'assistant', 'content': prefill});
      if (attempts <= 1) {
        yield* _anthropicClient.streamMessages(
          baseUrl: preset.baseUrl,
          apiKey: apiKey,
          model: preset.modelName,
          system: trimmedInstructions,
          messages: messages,
          temperature: preset.temperature,
          maxTokens: preset.maxTokens,
          topP: preset.topP,
          stop: preset.stopStrings,
          reasoningEffort: preset.reasoningEffort,
        );
        return;
      }
      var finalText = '';
      for (var attempt = 0; attempt < attempts; attempt++) {
        final buffer = StringBuffer();
        await for (final delta in _anthropicClient.streamMessages(
          baseUrl: preset.baseUrl,
          apiKey: apiKey,
          model: preset.modelName,
          system: trimmedInstructions,
          messages: messages,
          temperature: preset.temperature,
          maxTokens: preset.maxTokens,
          topP: preset.topP,
          stop: preset.stopStrings,
          reasoningEffort: preset.reasoningEffort,
        )) {
          buffer.write(delta);
        }
        finalText = buffer.toString();
        if (finalText.trim().isEmpty || !isRefusalText(finalText.trim())) break;
      }
      yield finalText;
      return;
    }

    final messages = <Map<String, dynamic>>[
      if (trimmedInstructions.isNotEmpty) {'role': 'system', 'content': trimmedInstructions},
    ];
    for (var i = 0; i < recent.length; i++) {
      final message = recent[i];
      final role = message.sender == BasicMessageSender.user ? 'user' : 'assistant';
      final isLast = i == recent.length - 1;
      final hasVisibleImage = isLast &&
          preset.supportsVision &&
          message.attachmentType == TalkAttachmentType.image &&
          message.attachmentPath != null;
      var text = message.content;
      // 문서 첨부에서 추출한 텍스트가 있으면 본문 뒤에 덧붙인다.
      if (message.sender == BasicMessageSender.user &&
          message.attachmentType == TalkAttachmentType.document &&
          (message.attachmentText?.trim().isNotEmpty ?? false)) {
        final fileName = message.attachmentPath == null ? '문서' : p.basename(message.attachmentPath!);
        text = text.isEmpty
            ? '첨부 문서($fileName) 내용:\n${message.attachmentText!.trim()}'
            : '$text\n\n첨부 문서($fileName) 내용:\n${message.attachmentText!.trim()}';
      }
      if (hasVisibleImage) {
        final dataUrl = await _imageDataUrl(message.attachmentPath!);
        messages.add({
          'role': role,
          'content': [
            {'type': 'text', 'text': text},
            {
              'type': 'image_url',
              'image_url': {'url': dataUrl},
            },
          ],
        });
      } else {
        messages.add({'role': role, 'content': text});
      }
    }

    if (attempts <= 1) {
      yield* _client.streamChatCompletion(
        baseUrl: preset.baseUrl,
        apiKey: apiKey,
        model: preset.modelName,
        messages: messages,
        temperature: preset.temperature,
        maxTokens: preset.maxTokens,
        topP: preset.topP,
        frequencyPenalty: preset.frequencyPenalty,
        presencePenalty: preset.presencePenalty,
        minP: preset.minP,
        repetitionPenalty: preset.repetitionPenalty,
        seed: preset.seed,
        stop: preset.stopStrings,
        reasoningEffort: preset.reasoningEffort,
        reasoningPrefill: prefill,
        openRouterZdrOnly: preset.openRouterZdrOnly,
        openRouterExcludeChinaProviders: preset.openRouterExcludeChinaProviders,
        openRouterExcludeTrainingProviders: preset.openRouterExcludeTrainingProviders,
      );
      return;
    }
    var finalText = '';
    for (var attempt = 0; attempt < attempts; attempt++) {
      finalText = await _bufferedReply(preset: preset, apiKey: apiKey, messages: messages);
      if (finalText.trim().isEmpty || !isRefusalText(finalText.trim())) break;
    }
    yield finalText;
  }

  Map<String, String> _toAnthropicMessage(BasicMessage message) {
    var text = message.content;
    if (message.sender == BasicMessageSender.user &&
        message.attachmentType == TalkAttachmentType.document &&
        (message.attachmentText?.trim().isNotEmpty ?? false)) {
      final fileName = message.attachmentPath == null ? '문서' : p.basename(message.attachmentPath!);
      text = text.isEmpty
          ? '첨부 문서($fileName) 내용:\n${message.attachmentText!.trim()}'
          : '$text\n\n첨부 문서($fileName) 내용:\n${message.attachmentText!.trim()}';
    }
    return {
      'role': message.sender == BasicMessageSender.user ? 'user' : 'assistant',
      'content': text,
    };
  }

  Future<String> _bufferedReply({
    required AiPreset preset,
    required String apiKey,
    required List<Map<String, dynamic>> messages,
  }) async {
    String? prefill;
    if (preset.reasoningPrefillEnabled && preset.reasoningPrefillText.trim().isNotEmpty) {
      prefill = preset.reasoningPrefillText.trim();
    }
    final buffer = StringBuffer();
    await for (final delta in _client.streamChatCompletion(
      baseUrl: preset.baseUrl,
      apiKey: apiKey,
      model: preset.modelName,
      messages: messages,
      temperature: preset.temperature,
      topP: preset.topP,
      frequencyPenalty: preset.frequencyPenalty,
      presencePenalty: preset.presencePenalty,
      minP: preset.minP,
      repetitionPenalty: preset.repetitionPenalty,
      seed: preset.seed,
      stop: preset.stopStrings,
      maxTokens: preset.maxTokens,
      reasoningEffort: preset.reasoningEffort,
      reasoningPrefill: prefill,
      openRouterZdrOnly: preset.openRouterZdrOnly,
      openRouterExcludeChinaProviders: preset.openRouterExcludeChinaProviders,
      openRouterExcludeTrainingProviders: preset.openRouterExcludeTrainingProviders,
    )) {
      buffer.write(delta);
    }
    return buffer.toString();
  }

  Future<String> _imageDataUrl(String path) async {
    final bytes = await File(path).readAsBytes();
    final ext = p.extension(path).replaceFirst('.', '').toLowerCase();
    final mime = switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'webp' => 'image/webp',
      'gif' => 'image/gif',
      _ => 'image/png',
    };
    return 'data:$mime;base64,${base64Encode(bytes)}';
  }
}
