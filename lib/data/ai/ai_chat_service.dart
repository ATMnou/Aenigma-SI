import 'dart:convert';
import 'dart:math';

import '../db/database.dart';
import '../korean_josa.dart';
import '../plugins/plot_plugin_settings.dart';
import '../plugins/plugin_directives.dart';
import '../plugins/plugin_prompt.dart';
import '../plugins/plugin_state.dart';
import '../repositories/ai_preset_repository.dart';
import '../repositories/character_repository.dart';
import '../repositories/chat_memory_repository.dart';
import '../repositories/chat_session_repository.dart';
import '../repositories/chat_turn_repository.dart';
import '../repositories/lorebook_repository.dart';
import '../repositories/plugin_state_repository.dart';
import '../repositories/plot_repository.dart';
import '../repositories/token_usage_repository.dart';
import '../secure/api_key_store.dart';
import 'anthropic_client.dart';
import 'context_budget.dart';
import 'local_llm/local_llm_engine.dart';
import 'message_format_parser.dart';
import 'openai_compatible_client.dart';
import 'prompt_builder.dart';
import 'prompt_macros.dart';
import 'refusal_detector.dart';
import 'summary_settings_store.dart';
import 'system_prompt_store.dart';
import 'vn_directive_parser.dart';

/// 스트리밍 생성을 도중에 멈출 수 있게 해주는 토큰. 채팅 화면에서 전송 버튼이 중지
/// 버튼으로 바뀌었을 때 눌리면 [cancel]이 호출된다. `await for` 루프 안에서 매 델타마다
/// [isCancelled]를 확인해 break하면, Dart가 하위 스트림 구독(HTTP 커넥션 포함)까지
/// 알아서 정리해준다.
class AiGenerationCancelToken {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  void cancel() => _cancelled = true;
}

/// 엔딩 플러그인의 '이야기 마무리하기'로 만든 엔딩 초안.
class EndingDraft {
  const EndingDraft({required this.title, required this.summary, required this.epilogue, required this.tone});

  final String title;
  final String summary;
  final String epilogue;

  /// 'happy' / 'bad' / 'neutral'.
  final String tone;
}

/// 요청 하나에 실을 메시지 배열과, 응답을 저장할 때 다시 필요한 정보.
class _PromptContext {
  const _PromptContext({required this.messages, required this.rosterCharacters, this.memory});

  final List<Map<String, String>> messages;

  /// AI가 연기하는 캐릭터들(플레이어블 캐릭터 제외).
  final List<Character> rosterCharacters;
  final String? memory;
}

/// 채팅 화면이 사용자의 메시지에 대한 AI 응답을 생성할 때 쓰는 오케스트레이터.
/// 프롬프트 조립 → 스트리밍 요청 → 응답 파싱 → 턴/버전별 저장까지 담당한다.
class AiChatService {
  AiChatService({required AppDatabase db, OpenAiCompatibleClient? client, AnthropicClient? anthropicClient})
      : _client = client ?? OpenAiCompatibleClient(),
        _anthropicClient = anthropicClient ?? AnthropicClient(),
        _characterRepo = CharacterRepository(db),
        _plotRepo = PlotRepository(db),
        _turnRepo = ChatTurnRepository(db),
        _sessionRepo = ChatSessionRepository(db),
        _tokenUsageRepo = TokenUsageRepository(db),
        _lorebookRepo = LorebookRepository(db),
        _memoryRepo = ChatMemoryRepository(db),
        _presetRepo = AiPresetRepository(db),
        _pluginRepo = PluginStateRepository(db),
        _apiKeyStore = ApiKeyStore(),
        _systemPromptStore = SystemPromptStore(),
        _summarySettingsStore = SummarySettingsStore();

  final OpenAiCompatibleClient _client;
  final AnthropicClient _anthropicClient;
  final CharacterRepository _characterRepo;
  final PlotRepository _plotRepo;
  final ChatTurnRepository _turnRepo;
  final ChatSessionRepository _sessionRepo;
  final TokenUsageRepository _tokenUsageRepo;
  final LorebookRepository _lorebookRepo;
  final ChatMemoryRepository _memoryRepo;
  final AiPresetRepository _presetRepo;
  final PluginStateRepository _pluginRepo;
  final ApiKeyStore _apiKeyStore;
  final SystemPromptStore _systemPromptStore;
  final SummarySettingsStore _summarySettingsStore;

  /// 새 유저 메시지에 대한 첫 응답. 새 턴을 만들고 버전 0을 채운다.
  ///
  /// [vnMode]가 true면(비주얼 노벨 플롯) 시스템 프롬프트에 씬 연출 지침을 덧붙이고,
  /// 응답을 [VnDirectiveParser]로 파싱해 배경/표정/주사위 태그를 걷어낸다.
  Future<void> generateReply({
    required int sessionId,
    required int plotId,
    required AiPreset preset,
    required String userProfileName,
    String userProfileDescription = '',
    required void Function(String accumulatedText) onDelta,
    void Function(String reasoning)? onReasoning,
    AiGenerationCancelToken? cancelToken,
    bool vnMode = false,
    List<VnBackground> vnBackgrounds = const [],
    bool vnDiceEnabled = true,
    void Function(VnDiceRequest request)? onVnDiceRequest,
    Character? playableCharacter,
  }) async {
    final turnId = await _turnRepo.createTurn(sessionId);
    await _generateVersion(
      sessionId: sessionId,
      plotId: plotId,
      preset: preset,
      userProfileName: userProfileName,
      userProfileDescription: userProfileDescription,
      turnId: turnId,
      versionIndex: 0,
      onDelta: onDelta,
      onReasoning: onReasoning,
      cancelToken: cancelToken,
      vnMode: vnMode,
      vnBackgrounds: vnBackgrounds,
      vnDiceEnabled: vnDiceEnabled,
      onVnDiceRequest: onVnDiceRequest,
      playableCharacter: playableCharacter,
    );
  }

  /// '재시도'. 같은 턴 아래 새 버전을 만들어서 활성 버전으로 전환한다.
  Future<void> retryReply({
    required int sessionId,
    required int plotId,
    required AiPreset preset,
    required String userProfileName,
    String userProfileDescription = '',
    required int turnId,
    required void Function(String accumulatedText) onDelta,
    void Function(String reasoning)? onReasoning,
    AiGenerationCancelToken? cancelToken,
    bool vnMode = false,
    List<VnBackground> vnBackgrounds = const [],
    bool vnDiceEnabled = true,
    void Function(VnDiceRequest request)? onVnDiceRequest,
  }) async {
    final nextIndex = await _turnRepo.nextVersionIndex(turnId);
    await _generateVersion(
      sessionId: sessionId,
      plotId: plotId,
      preset: preset,
      userProfileName: userProfileName,
      userProfileDescription: userProfileDescription,
      turnId: turnId,
      versionIndex: nextIndex,
      onDelta: onDelta,
      onReasoning: onReasoning,
      cancelToken: cancelToken,
      vnMode: vnMode,
      vnBackgrounds: vnBackgrounds,
      vnDiceEnabled: vnDiceEnabled,
      onVnDiceRequest: onVnDiceRequest,
    );
    await _turnRepo.setActiveVersion(turnId, nextIndex);
  }

  /// 'AI 수정'. 현재 활성 버전 내용 + 사용자 지시를 모델에게 함께 전달해 다시 쓰게 하고,
  /// 결과를 새 버전으로 저장한 뒤 활성 버전으로 전환한다.
  Future<void> reviseReply({
    required int sessionId,
    required int plotId,
    required AiPreset preset,
    required String userProfileName,
    String userProfileDescription = '',
    required int turnId,
    required String instruction,
    required void Function(String accumulatedText) onDelta,
    void Function(String reasoning)? onReasoning,
    AiGenerationCancelToken? cancelToken,
  }) async {
    final turn = await _turnRepo.getTurn(turnId);
    if (turn == null) return;
    final currentMessages = await _turnRepo.getVersionMessages(turnId, turn.activeVersionIndex);
    final characters = await _characterRepo.getByPlot(plotId);
    final currentRawText = PromptBuilder.reconstructRawText(messages: currentMessages, characters: characters);

    final nextIndex = await _turnRepo.nextVersionIndex(turnId);
    await _generateVersion(
      sessionId: sessionId,
      plotId: plotId,
      preset: preset,
      userProfileName: userProfileName,
      userProfileDescription: userProfileDescription,
      turnId: turnId,
      versionIndex: nextIndex,
      onDelta: onDelta,
      onReasoning: onReasoning,
      cancelToken: cancelToken,
      extraMessages: [
        {'role': 'assistant', 'content': currentRawText},
        {'role': 'user', 'content': '방금 그 답변을 다음 지시에 따라 다시 써 주세요: ${instruction.trim()}'},
      ],
    );
    await _turnRepo.setActiveVersion(turnId, nextIndex);
  }

  /// '이어쓰기'. 토큰 제한이나 중지로 끊긴 활성 버전의 뒷부분을 이어서 생성하고, 새 버전을
  /// 만들지 않고 같은 버전에 합친다. [onDelta]에는 원래 답변까지 포함한 전체 원문을 넘긴다.
  Future<void> continueReply({
    required int sessionId,
    required int plotId,
    required AiPreset preset,
    required String userProfileName,
    String userProfileDescription = '',
    required int turnId,
    required void Function(String accumulatedText) onDelta,
    void Function(String reasoning)? onReasoning,
    AiGenerationCancelToken? cancelToken,
  }) async {
    final turn = await _turnRepo.getTurn(turnId);
    if (turn == null) return;
    final currentMessages = await _turnRepo.getVersionMessages(turnId, turn.activeVersionIndex);
    final characters = await _characterRepo.getByPlot(plotId);
    final original = PromptBuilder.reconstructRawText(messages: currentMessages, characters: characters);
    final plugin = await _pluginContext(sessionId: sessionId, plotId: plotId, beforeTurnId: turnId);

    final context = await _buildContext(
      sessionId: sessionId,
      plotId: plotId,
      preset: preset,
      userProfileName: userProfileName,
      userProfileDescription: userProfileDescription,
      beforeTurnId: turnId,
      extraSystemBlock: plugin?.block ?? '',
      extraMessages: [
        {'role': 'assistant', 'content': original},
        {
          'role': 'user',
          'content': '방금 그 답변이 중간에 끊겼어요. 이미 쓴 내용은 반복하지 말고, 끊긴 바로 그 글자 다음부터 자연스럽게 '
              '이어서 써 주세요. 같은 화자가 이어서 말하는 동안에는 "@이름:" 태그를 다시 붙이지 마세요.',
        },
      ],
    );
    final rawContinuation = await _generateText(
      preset: preset,
      messages: context.messages,
      onDelta: (text) => onDelta(
        PromptBuilder.joinContinuation(original, plugin == null ? text : PluginDirectiveParser.stripForPreview(text)),
      ),
      onReasoning: onReasoning,
      cancelToken: cancelToken,
    );
    var continuation = rawContinuation;
    if (plugin != null) {
      final parsed = PluginDirectiveParser.parse(rawContinuation);
      continuation = parsed.cleanText;
      final existing = await _pluginRepo.getRecord(turnId, turn.activeVersionIndex);
      await _pluginRepo.saveRecord(
        sessionId: sessionId,
        turnId: turnId,
        versionIndex: turn.activeVersionIndex,
        state: PluginEngine.apply(
          previous: existing ?? plugin.before.carriedForward(),
          directives: parsed.directives,
          settings: plugin.settings,
          isNewTurn: false,
        ),
      );
    }
    if (continuation.trim().isEmpty) return;
    await applyManualEdit(
      turnId: turnId,
      plotId: plotId,
      activeVersionIndex: turn.activeVersionIndex,
      editedRawText: PromptBuilder.joinContinuation(original, continuation),
    );
  }

  /// '기억 보기 > 다시 만들기'. 직접 고친 내용까지 버리고 원본 대화에서 요약을 새로 만든다.
  /// 아직 컨텍스트 밖으로 밀려난 대화가 없거나 요약이 꺼져 있으면 아무것도 바꾸지 않고
  /// null을 돌려준다.
  Future<String?> regenerateMemory({
    required int sessionId,
    required int plotId,
    required AiPreset preset,
    required String userProfileName,
    String userProfileDescription = '',
  }) async {
    final context = await _buildContext(
      sessionId: sessionId,
      plotId: plotId,
      preset: preset,
      userProfileName: userProfileName,
      userProfileDescription: userProfileDescription,
      rebuildMemory: true,
    );
    return context.memory;
  }

  /// '수정'(직접 편집). 편집한 원문을 다시 파싱해서 지금 활성 버전의 말풍선들을 통째로 교체한다.
  /// AI 호출은 일어나지 않는다.
  Future<void> applyManualEdit({
    required int turnId,
    required int plotId,
    required int activeVersionIndex,
    required String editedRawText,
  }) async {
    final characters = await _characterRepo.getByPlot(plotId);
    final segments = MessageFormatParser.parse(editedRawText);
    await _turnRepo.replaceVersionMessages(
      turnId: turnId,
      versionIndex: activeVersionIndex,
      segments: segments,
      resolveCharacterId: (name) => _matchCharacter(characters, name)?.id,
    );
  }

  /// 채팅 화면의 번개 버튼. 지금까지의 대화를 보고 유저가 다음에 보낼 법한 메시지 후보를
  /// 서로 다른 방향으로 3개 만들어 돌려준다. 대화 기록에는 아무것도 남기지 않는다.
  Future<List<String>> generateSuggestions({
    required int sessionId,
    required int plotId,
    required AiPreset preset,
    required String userProfileName,
    Character? playableCharacter,
  }) async {
    final buffer = StringBuffer();
    await for (final delta in _streamAuxCompletion(
      sessionId: sessionId,
      plotId: plotId,
      preset: preset,
      userProfileName: userProfileName,
      playableCharacter: playableCharacter,
      instruction: '지금까지의 대화를 참고해서, $userProfileName(플레이어)가 다음에 보낼 법한 메시지 후보를 서로 다른 방향으로 3개 제안해줘. '
          '각 후보는 채팅 입력창에 그대로 넣을 수 있는 짧은 대사/행동 묘사(1~2문장)로 써. '
          '다른 설명 없이 다음 형식의 JSON 배열만 출력해: ["후보1", "후보2", "후보3"]',
    )) {
      buffer.write(delta);
    }
    return _parseSuggestionArray(buffer.toString());
  }

  /// 채팅 화면의 스냅샷 버튼. 지금까지의 장면을 이미지 생성 AI에게 줄 한 문단짜리
  /// 묘사 프롬프트로 요약해서 돌려준다. 실제 이미지 생성은 [ImageGenClient]가 담당한다.
  Future<String> summarizeSceneForSnapshot({
    required int sessionId,
    required int plotId,
    required AiPreset preset,
    required String userProfileName,
  }) async {
    final buffer = StringBuffer();
    await for (final delta in _streamAuxCompletion(
      sessionId: sessionId,
      plotId: plotId,
      preset: preset,
      userProfileName: userProfileName,
      instruction: '방금까지의 장면을 한 장의 삽화로 그린다면 어떤 모습일지, 등장인물의 외모/표정/포즈, 배경, 분위기를 이미지 생성 AI가 '
          '이해할 수 있도록 한 문단으로 구체적으로 묘사해줘. 다른 설명이나 따옴표 없이 묘사 내용만 출력해.',
    )) {
      buffer.write(delta);
    }
    final result = buffer.toString().trim();
    if (result.isEmpty) {
      throw StateError('장면을 요약하지 못했어요.');
    }
    return result;
  }

  /// 엔딩 플러그인의 '이야기 마무리하기'. 지금까지의 이야기를 결말로 마무리하는 엔딩 제목/요약/
  /// 에필로그를 만든다. 대화 기록에는 아무것도 남기지 않는다(저장은 호출부가 엔딩 모음에 한다).
  Future<EndingDraft> generateEnding({
    required int sessionId,
    required int plotId,
    required AiPreset preset,
    required String userProfileName,
    String userProfileDescription = '',
  }) async {
    final context = await _buildContext(
      sessionId: sessionId,
      plotId: plotId,
      preset: preset,
      userProfileName: userProfileName,
      userProfileDescription: userProfileDescription,
      extraMessages: [
        {
          'role': 'user',
          'content': '(OOC: 롤플레이를 잠시 멈추고 요청합니다.) 지금까지의 이야기를 하나의 결말로 마무리하는 엔딩을 써 주세요. '
              '지금까지 일어난 일과 인물들의 관계를 충실히 반영하고, 새로운 설정을 함부로 덧붙이지 마세요. '
              '플레이어는 "$userProfileName"(이)라는 이름으로 쓰세요. 다른 설명이나 코드 블록 없이 다음 형식의 JSON 객체 하나만 출력하세요:\n'
              '{"title": "엔딩 제목(15자 이내, 여운이 남게)", "summary": "엔딩 카드에 들어갈 한두 문장 요약", '
              '"epilogue": "결말 이후의 이야기를 담은 에필로그. 소설 같은 나레이션 문체로 4~8문단, 문단 사이는 빈 줄", '
              '"tone": "happy, bad, neutral 중 하나(행복한 결말이면 happy, 비극이면 bad)"}',
        },
      ],
    );
    final raw = await completeOneShot(preset: preset, messages: context.messages);
    final draft = _parseEnding(raw, userProfileName);
    if (draft == null) throw StateError('엔딩을 만들지 못했어요.');
    return draft;
  }

  EndingDraft? _parseEnding(String raw, String userName) {
    String clean(Object? value) => (value?.toString() ?? '').replaceAll('{{user}}', userName).trim();
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start != -1 && end > start) {
      try {
        final decoded = jsonDecode(raw.substring(start, end + 1));
        if (decoded is Map) {
          final epilogue = clean(decoded['epilogue']);
          if (epilogue.isNotEmpty) {
            final tone = decoded['tone']?.toString().trim().toLowerCase();
            return EndingDraft(
              title: clean(decoded['title']).isEmpty ? '에필로그' : clean(decoded['title']),
              summary: clean(decoded['summary']),
              epilogue: epilogue,
              tone: const ['happy', 'bad', 'neutral'].contains(tone) ? tone! : 'neutral',
            );
          }
        }
      } catch (_) {
        // 아래에서 원문을 그대로 에필로그로 쓴다.
      }
    }
    final text = clean(raw);
    if (text.isEmpty) return null;
    return EndingDraft(title: '에필로그', summary: '', epilogue: text, tone: 'neutral');
  }

  /// 플롯에 플러그인이 하나라도 켜져 있으면 [beforeTurnId] 직전의 플러그인 상태와 AI 지침 블록을
  /// 돌려준다. 다 꺼져 있으면 null(플러그인 처리를 아예 건너뛴다).
  Future<({PlotPluginSettings settings, PluginState before, String block})?> _pluginContext({
    required int sessionId,
    required int plotId,
    int? beforeTurnId,
  }) async {
    final settings = await _pluginRepo.settingsFor(plotId);
    if (!settings.anyEnabled) return null;
    final before = await _pluginRepo.stateBefore(sessionId: sessionId, plotId: plotId, beforeTurnId: beforeTurnId);
    final session = await _sessionRepo.getById(sessionId);
    final block = PluginPromptBuilder.build(
      settings: settings,
      state: before.state,
      endingAutoSuggest: session?.endingAutoSuggest ?? true,
    );
    return (settings: settings, before: before.state, block: block);
  }

  /// 세션/턴에 저장하지 않는 단발성 생성(플롯 AI 생성, 게임 상대 수 선택 등)에 쓰는 범용
  /// 호출. 스트리밍을 다 모아서 완성된 텍스트만 돌려주되, 채팅 응답과 마찬가지로 토큰
  /// 사용량이 오면 [_tokenUsageRepo]에 기록해서 마이페이지 내역에서 빠지지 않게 한다.
  /// [autoRetryOnRefusal]이 켜진 프리셋이면 거부로 판단된 응답은 버리고 다시 생성한다.
  Future<String> completeOneShot({
    required AiPreset preset,
    required List<Map<String, String>> messages,
    bool webSearch = false,
  }) async {
    final attempts = _maxAttempts(preset);
    var result = '';
    TokenUsage? usage;
    for (var attempt = 0; attempt < attempts; attempt++) {
      final buffer = StringBuffer();
      TokenUsage? attemptUsage;
      await for (final delta in _streamCompletion(
        preset: preset,
        messages: messages,
        webSearch: webSearch,
        onUsage: (u) => attemptUsage = u,
      )) {
        buffer.write(delta);
      }
      usage = attemptUsage ?? usage;
      result = buffer.toString().trim();
      if (result.isEmpty) break;
      if (attempt + 1 >= attempts || !isRefusalText(result)) break;
    }
    if (usage != null) {
      final logged = usage;
      await _tokenUsageRepo.log(
        presetName: preset.name,
        baseUrl: preset.baseUrl,
        modelName: preset.modelName,
        promptTokens: logged.promptTokens,
        completionTokens: logged.completionTokens,
        costUsd: logged.costUsd,
        provider: logged.provider,
      );
    }
    return result;
  }

  /// 네이티브 웹 검색을 켤 수 있는 조합인지(로컬 모델은 지원 안 함, 원격은 OpenRouter 또는
  /// OpenAI 계열 OpenAI 호환 엔드포인트만 - Anthropic 형식은 이 앱에서 아직 별도 지원 안 함).
  static bool supportsWebSearch(AiPreset preset) {
    if (preset.isLocal) return false;
    if (preset.endpointFormat == AiEndpointFormat.anthropic) return false;
    final host = Uri.tryParse(preset.baseUrl)?.host.toLowerCase() ?? '';
    return host.contains('openrouter.ai') || host.contains('openai.com');
  }

  /// [generateSuggestions]/[summarizeSceneForSnapshot]가 공유하는 보조 호출.
  /// 지금까지의 대화 기록 + [instruction]을 전달해 스트리밍 응답을 그대로 넘긴다.
  Stream<String> _streamAuxCompletion({
    required int sessionId,
    required int plotId,
    required AiPreset preset,
    required String userProfileName,
    String userProfileDescription = '',
    Character? playableCharacter,
    required String instruction,
  }) async* {
    final context = await _buildContext(
      sessionId: sessionId,
      plotId: plotId,
      preset: preset,
      userProfileName: userProfileName,
      userProfileDescription: userProfileDescription,
      playableCharacter: playableCharacter,
      extraMessages: [
        {'role': 'user', 'content': instruction},
      ],
      auxiliary: true,
    );
    yield* _streamCompletion(preset: preset, messages: context.messages);
  }

  /// [preset.isLocal]이면 기기 내장 llama.cpp 엔진으로, 아니면 원격 OpenAI 호환
  /// 엔드포인트로 스트리밍 요청을 보낸다. 두 경로 모두 같은 메시지 배열을 공유한다.
  /// [hideReasoning]이 켜진 프리셋이면 추론 콜백을 흘려보내지 않아 화면에 사고
  /// 과정이 보이지 않는다(공개하는 모델에 한해 의미가 있다).
  Stream<String> _streamCompletion({
    required AiPreset preset,
    required List<Map<String, String>> messages,
    void Function(TokenUsage usage)? onUsage,
    void Function(String reasoning)? onReasoning,
    bool webSearch = false,
    List<String> stop = const [],
  }) async* {
    final effectiveOnReasoning = preset.hideReasoning ? null : onReasoning;
    final prefill = _prefillFor(preset);
    if (preset.isLocal) {
      final source = preset.localModelSource;
      if (source == null || source.isEmpty) {
        throw StateError('선택한 프리셋에 로컬 모델이 설정되어 있지 않아요.');
      }
      if (LocalLlmEngine.instance.current?.source != source) {
        await LocalLlmEngine.instance.load(source: source, label: preset.modelName);
      }
      final localMessages = [
        ...PromptBuilder.foldSystemMessages(messages),
        if (prefill != null) {'role': 'assistant', 'content': prefill},
      ];
      yield* LocalLlmEngine.instance.streamChat(
        messages: localMessages,
        temperature: preset.temperature,
        topK: preset.topK,
        topP: preset.topP,
        presencePenalty: preset.presencePenalty,
        minP: preset.minP,
        repetitionPenalty: preset.repetitionPenalty,
        seed: preset.seed,
        stop: stop,
        maxTokens: preset.maxTokens,
        reasoningEffort: preset.reasoningEffort,
        onReasoning: effectiveOnReasoning,
      );
      return;
    }

    final apiKey = await _apiKeyStore.read(preset.id);
    if (apiKey == null || apiKey.isEmpty) {
      throw StateError('선택한 프리셋에 API 키가 설정되어 있지 않아요.');
    }

    if (preset.endpointFormat == AiEndpointFormat.anthropic) {
      String? system;
      final rest = <Map<String, String>>[];
      for (final message in PromptBuilder.foldSystemMessages(messages)) {
        if (message['role'] == 'system') {
          system = message['content'];
        } else {
          rest.add(message);
        }
      }
      if (prefill != null) rest.add({'role': 'assistant', 'content': prefill});
      yield* _anthropicClient.streamMessages(
        baseUrl: preset.baseUrl,
        apiKey: apiKey,
        model: preset.modelName,
        system: system,
        messages: rest,
        stop: stop,
        temperature: preset.temperature,
        topP: preset.topP,
        maxTokens: preset.maxTokens,
        reasoningEffort: preset.reasoningEffort,
        onUsage: onUsage,
        onReasoning: effectiveOnReasoning,
      );
      return;
    }

    yield* _client.streamChatCompletion(
      baseUrl: preset.baseUrl,
      apiKey: apiKey,
      model: preset.modelName,
      messages: messages,
      temperature: preset.temperature,
      topK: preset.topK,
      topP: preset.topP,
      frequencyPenalty: preset.frequencyPenalty,
      presencePenalty: preset.presencePenalty,
      minP: preset.minP,
      repetitionPenalty: preset.repetitionPenalty,
      seed: preset.seed,
      stop: stop,
      maxTokens: preset.maxTokens,
      reasoningEffort: preset.reasoningEffort,
      reasoningPrefill: prefill,
      openRouterZdrOnly: preset.openRouterZdrOnly,
      openRouterExcludeChinaProviders: preset.openRouterExcludeChinaProviders,
      openRouterExcludeTrainingProviders: preset.openRouterExcludeTrainingProviders,
      webSearch: webSearch,
      onUsage: onUsage,
      onReasoning: effectiveOnReasoning,
    );
  }

  /// 프리셋의 reasoning prefill 설정에서 실제 요청에 실을 프리필 본문을 뽑는다.
  /// 끔이거나 본문이 비어 있으면 null(프리필 없이 동작).
  String? _prefillFor(AiPreset preset) {
    if (!preset.reasoningPrefillEnabled) return null;
    final text = preset.reasoningPrefillText.trim();
    return text.isEmpty ? null : text;
  }

  /// 거부 시 자동 재시도가 켜져 있으면 1+재시도 횟수만큼, 아니면 1회만 시도한다.
  int _maxAttempts(AiPreset preset) {
    if (!preset.autoRetryOnRefusal) return 1;
    return preset.refusalMaxRetries.clamp(1, 5) + 1;
  }

  List<String> _parseSuggestionArray(String raw) {
    final trimmed = raw.trim();
    final start = trimmed.indexOf('[');
    final end = trimmed.lastIndexOf(']');
    if (start == -1 || end == -1 || end <= start) return const [];
    try {
      final decoded = jsonDecode(trimmed.substring(start, end + 1));
      if (decoded is List) {
        return decoded.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).take(3).toList();
      }
    } catch (_) {
      // 모델이 JSON 형식을 안 지켰으면 빈 목록으로 처리한다.
    }
    return const [];
  }

  /// 컨텍스트 제한으로 잘려나가는 [dropped]를 장기 기억(요약)으로 남겨서 시스템 프롬프트에
  /// 얹어준다. 잘리는 경계가 이전과 같으면 저장된 요약을 그대로 재사용하고, 경계가 바뀌었을
  /// 때만 다시 요약한다(요약을 요약하는 식으로 점점 부정확해지는 걸 피하려고, 매번 원본
  /// 대화에서 다시 만든다).
  ///
  /// 사용자가 직접 고친 기억이 있으면 그 글은 그대로 두고, 고친 시점 이후에 잘려나간 대화만
  /// 요약해서 뒤에 붙인다. [rebuild]면 저장된 요약과 직접 고친 글을 모두 무시하고 새로 만든다.
  Future<String?> _ensureMemorySummary({
    required int sessionId,
    required AiPreset preset,
    required List<ChatMessage> dropped,
    required List<Character> characters,
    required ChatMemorySummary? existing,
    bool rebuild = false,
  }) async {
    final pinnedText = rebuild ? null : existing?.pinnedText;
    final summarySettings = await _summarySettingsStore.read();
    if (!summarySettings.enabled || dropped.isEmpty) return pinnedText;

    final lastDroppedId = dropped.last.id;
    if (!rebuild && existing != null && existing.coveredUpToMessageId == lastDroppedId) {
      return existing.summaryText;
    }

    var toSummarize = dropped;
    if (pinnedText != null) {
      final pinnedUpTo = existing?.pinnedUpToMessageId ?? 0;
      final pinnedIndex = dropped.indexWhere((m) => m.id == pinnedUpTo);
      toSummarize = pinnedIndex == -1
          ? dropped.where((m) => m.id > pinnedUpTo).toList()
          : dropped.sublist(pinnedIndex + 1);
      if (toSummarize.isEmpty) return pinnedText;
    }

    final rawText = PromptBuilder.reconstructRawText(messages: toSummarize, characters: characters);
    final summaryPreset = summarySettings.presetId == null
        ? preset
        : (await _presetRepo.getById(summarySettings.presetId!)) ?? preset;
    final summary = await _summarizeHistory(summaryPreset, rawText, customPrompt: summarySettings.customPrompt);
    final text = pinnedText == null ? summary : '$pinnedText\n\n$summary';
    if (rebuild) await _memoryRepo.clearPinned(sessionId);
    await _memoryRepo.upsert(sessionId: sessionId, coveredUpToMessageId: lastDroppedId, summaryText: text);
    return text;
  }

  Future<String> _summarizeHistory(AiPreset preset, String rawText, {String? customPrompt}) async {
    final messages = <Map<String, String>>[
      {
        'role': 'system',
        'content': customPrompt?.trim().isNotEmpty == true
            ? customPrompt!.trim()
            : '너는 롤플레이 채팅의 오래된 대화 기록을 요약하는 도우미야. 아래 대화 기록을 앞으로 이어질 롤플레이에 '
                '필요한 핵심 사실/설정/관계 변화 위주로 5~10문장 정도로 압축해줘. 대화체가 아니라 요약문으로 쓰고, '
                '다른 설명 없이 요약 내용만 출력해.',
      },
      {'role': 'user', 'content': rawText},
    ];
    final summary = await completeOneShot(preset: preset, messages: messages);
    return summary.isEmpty ? '(요약 실패)' : summary;
  }

  /// 시스템 프롬프트, 장기 기억, 대화 기록, 지침들을 조립해서 요청에 실을 메시지 배열을 만든다.
  ///
  /// [beforeTurnId]가 있으면 그 턴 직전까지의 기록만 쓴다. [auxiliary]면(추천 답변/장면 요약)
  /// 캐릭터 응답을 겨냥한 지침(작가 노트, post_history_instructions 등)과 장기 기억을 뺀다.
  Future<_PromptContext> _buildContext({
    required int sessionId,
    required int plotId,
    required AiPreset preset,
    required String userProfileName,
    String userProfileDescription = '',
    Character? playableCharacter,
    int? beforeTurnId,
    List<Map<String, String>> extraMessages = const [],
    String extraSystemBlock = '',
    bool auxiliary = false,
    bool rebuildMemory = false,
  }) async {
    final plot = await _plotRepo.getById(plotId);
    final characters = await _characterRepo.getByPlot(plotId);
    // 플레이어블 캐릭터는 AI가 통제하는 NPC 로스터가 아니라 플레이어 본인이다 - 선택되지
    // 않은 다른 플레이어블 캐릭터가 이야기에 등장하지 않도록 로스터에서 전부 제외하고,
    // 선택된 캐릭터의 이름/설명은 [플레이어] 페르소나 쪽으로 병합한다.
    final rosterCharacters = characters.where((c) => !c.isPlayable).toList();
    final effectiveUserName = playableCharacter?.name ?? userProfileName;
    final effectiveUserDescription = [userProfileDescription, playableCharacter?.description ?? '']
        .where((s) => s.trim().isNotEmpty)
        .join('\n\n');
    final history = PromptBuilder.visibleHistory(await _turnRepo.historyBeforeTurn(sessionId, beforeTurnId));

    final systemPrompt = PromptBuilder.buildSystemPrompt(
      plot: plot,
      characters: rosterCharacters,
      userProfileName: effectiveUserName,
      userProfileDescription: effectiveUserDescription,
      additionalSystemPrompt: preset.additionalSystemPrompt,
      loreContext: await _lorebookRepo.buildLoreContext(plotId, history.map((m) => m.content).toList()),
      customTemplate: await _systemPromptStore.read(),
      extraSystemBlock: extraSystemBlock,
      macroSeed: sessionId,
    );

    String expand(String text) => KoreanJosaMacro.resolve(
          PromptMacros.resolve(
            PromptBuilder.withoutOriginal(text),
            charName: PromptBuilder.primaryCharacterName(rosterCharacters),
            pickSeed: sessionId,
          ),
          aliases: {'{{user}}': effectiveUserName},
        );
    final session = auxiliary ? null : await _sessionRepo.getById(sessionId);
    final injections = [
      if (!auxiliary && plot != null)
        DepthInjection(
          content: expand(plot.depthPrompt),
          depth: plot.depthPromptDepth,
          role: plot.depthPromptRole,
        ),
      if (session != null)
        DepthInjection(content: expand(session.authorNote), depth: session.authorNoteDepth),
    ];
    final postHistory = auxiliary ? '' : expand(plot?.postHistoryInstructions ?? '');

    final existingMemory = auxiliary ? null : await _memoryRepo.getForSession(sessionId);
    final memoryTokens = estimateTokens(existingMemory?.summaryText ?? '');
    final reservedTokens = [
      systemPrompt,
      postHistory,
      for (final injection in injections) injection.content,
      for (final message in extraMessages) message['content']!,
    ].fold(existingMemory?.pinnedText == null ? 0 : memoryTokens, (sum, text) => sum + estimateTokens(text));
    final contents = history.map((m) => m.content).toList();
    var droppedCount = preset.droppedMessageCount(contents, reservedTokens: reservedTokens);
    if (droppedCount > 0 && !auxiliary && existingMemory?.pinnedText == null) {
      // 잘려나간 만큼 요약이 새로 붙으므로, 요약이 들어갈 자리까지 비운다.
      droppedCount = preset.droppedMessageCount(
        contents,
        reservedTokens: reservedTokens + max(memoryTokens, _expectedSummaryTokens),
      );
    }

    final memory = auxiliary
        ? null
        : await _ensureMemorySummary(
            sessionId: sessionId,
            preset: preset,
            dropped: history.sublist(0, droppedCount),
            characters: characters,
            existing: existingMemory,
            rebuild: rebuildMemory,
          );

    return _PromptContext(
      rosterCharacters: rosterCharacters,
      memory: memory,
      messages: [
        {'role': 'system', 'content': systemPrompt},
        if (memory != null) {'role': 'system', 'content': '이전 대화 요약:\n$memory'},
        ...PromptBuilder.injectAtDepth(
          PromptBuilder.buildHistoryMessages(history: history.sublist(droppedCount), characters: characters),
          injections,
        ),
        if (postHistory.isNotEmpty) {'role': 'system', 'content': postHistory},
        ...extraMessages,
      ],
    );
  }

  /// 5~10문장짜리 요약이 차지할 것으로 보는 토큰.
  static const _expectedSummaryTokens = 800;

  /// 대화 응답 하나를 스트리밍으로 받아 전체 텍스트를 돌려준다. 거부 시 자동 재시도와 토큰
  /// 사용량 기록까지 처리한다. 중지하면 그때까지 받은 텍스트를 돌려준다.
  Future<String> _generateText({
    required AiPreset preset,
    required List<Map<String, String>> messages,
    required void Function(String accumulatedText) onDelta,
    void Function(String reasoning)? onReasoning,
    AiGenerationCancelToken? cancelToken,
  }) async {
    final attempts = _maxAttempts(preset);
    final buffer = StringBuffer();
    TokenUsage? usage;
    for (var attempt = 0; attempt < attempts; attempt++) {
      if (attempt > 0) {
        // 거부된 응답은 버리고 처음부터 다시 받는다. 미리보기도 비워서
        // 거부 문구가 화면에 남지 않게 한다.
        buffer.clear();
        onDelta('');
      }
      await for (final delta in _streamCompletion(
        preset: preset,
        messages: messages,
        onUsage: (u) => usage = u,
        onReasoning: onReasoning,
        stop: preset.stopStrings,
      )) {
        buffer.write(delta);
        onDelta(buffer.toString());
        if (cancelToken?.isCancelled == true) break;
      }
      if (cancelToken?.isCancelled == true) break;
      if (attempt + 1 >= attempts) break;
      if (!isRefusalText(buffer.toString().trim())) break;
    }

    if (usage != null) {
      await _tokenUsageRepo.log(
        presetName: preset.name,
        baseUrl: preset.baseUrl,
        modelName: preset.modelName,
        promptTokens: usage!.promptTokens,
        completionTokens: usage!.completionTokens,
        costUsd: usage!.costUsd,
        provider: usage!.provider,
      );
    }

    return buffer.toString();
  }

  Future<void> _generateVersion({
    required int sessionId,
    required int plotId,
    required AiPreset preset,
    required String userProfileName,
    String userProfileDescription = '',
    required int turnId,
    required int versionIndex,
    required void Function(String accumulatedText) onDelta,
    void Function(String reasoning)? onReasoning,
    AiGenerationCancelToken? cancelToken,
    List<Map<String, String>> extraMessages = const [],
    bool vnMode = false,
    List<VnBackground> vnBackgrounds = const [],
    bool vnDiceEnabled = true,
    void Function(VnDiceRequest request)? onVnDiceRequest,
    Character? playableCharacter,
  }) async {
    // 스토리챗 플러그인(달력·시계, 퀘스트, 돌발 이벤트 등). 비주얼 노벨은 자체 연출 태그를 쓴다.
    final plugin = vnMode ? null : await _pluginContext(sessionId: sessionId, plotId: plotId, beforeTurnId: turnId);
    final context = await _buildContext(
      sessionId: sessionId,
      plotId: plotId,
      preset: preset,
      userProfileName: userProfileName,
      userProfileDescription: userProfileDescription,
      playableCharacter: playableCharacter,
      beforeTurnId: turnId,
      extraMessages: extraMessages,
      extraSystemBlock: vnMode
          ? VnDirectiveParser.buildSystemInstructions(backgrounds: vnBackgrounds, diceEnabled: vnDiceEnabled)
          : plugin?.block ?? '',
    );
    var fullText = (await _generateText(
      preset: preset,
      messages: context.messages,
      onDelta: plugin == null ? onDelta : (text) => onDelta(PluginDirectiveParser.stripForPreview(text)),
      onReasoning: onReasoning,
      cancelToken: cancelToken,
    ))
        .trim();
    if (plugin != null) {
      final parsed = PluginDirectiveParser.parse(fullText);
      fullText = parsed.cleanText;
      if (fullText.isNotEmpty) {
        await _pluginRepo.saveRecord(
          sessionId: sessionId,
          turnId: turnId,
          versionIndex: versionIndex,
          state: PluginEngine.apply(
            previous: plugin.before,
            directives: parsed.directives,
            settings: plugin.settings,
            isNewTurn: true,
          ),
        );
      }
    }
    if (fullText.isEmpty) return;

    List<ParsedSpeechSegment> segments;
    if (vnMode) {
      final parsed = VnDirectiveParser.parse(fullText, backgrounds: vnBackgrounds);
      segments = parsed.segments;
      if (parsed.diceRequest != null) onVnDiceRequest?.call(parsed.diceRequest!);
    } else {
      segments = MessageFormatParser.parse(fullText);
    }
    await _turnRepo.addVersionMessages(
      sessionId: sessionId,
      turnId: turnId,
      versionIndex: versionIndex,
      segments: segments,
      resolveCharacterId: (name) => _matchCharacter(context.rosterCharacters, name)?.id,
    );
  }

  /// AI가 등록된 캐릭터 이름을 그대로 쓰지 않고 앞뒤에 수식어를 붙이는 경우가 있어서,
  /// 정확히 일치하지 않으면 서로 포함 관계인지도 확인해 최대한 매칭을 살린다.
  Character? _matchCharacter(List<Character> characters, String speakerName) {
    final normalized = speakerName.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    for (final c in characters) {
      if (c.name.trim().toLowerCase() == normalized) return c;
    }
    for (final c in characters) {
      final name = c.name.trim().toLowerCase();
      if (name.isEmpty) continue;
      if (normalized.contains(name) || name.contains(normalized)) return c;
    }
    return null;
  }
}
