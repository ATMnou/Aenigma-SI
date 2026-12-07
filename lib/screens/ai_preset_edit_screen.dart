import 'package:flutter/material.dart';

import '../data/ai/model_catalog_service.dart';
import '../data/db/database.dart';
import '../data/repositories/ai_preset_repository.dart';
import '../l10n/app_localizations.dart';
import '../data/theme/color_palette.dart';
import '../data/theme/palette_scope.dart';
import '../widgets/api_key_guide_dialog.dart';

/// Base URL 자동완성으로 제안하는 OpenAI 호환 제공사 목록.
class _KnownBaseUrl {
  const _KnownBaseUrl(this.name, this.url);

  final String name;
  final String url;
}

const _knownBaseUrls = <_KnownBaseUrl>[
  _KnownBaseUrl('OpenRouter', 'https://openrouter.ai/api/v1'),
  _KnownBaseUrl('Featherless', 'https://api.featherless.ai/v1'),
  _KnownBaseUrl('AtlasCloud', 'https://api.atlascloud.ai/v1'),
  _KnownBaseUrl('NanoGPT', 'https://nano-gpt.com/api/v1'),
  _KnownBaseUrl('OrcaRouter', 'https://api.orcarouter.ai/v1'),
  _KnownBaseUrl('Refuseless', 'https://api.refuseless.com/v1'),
  _KnownBaseUrl('KT Token Factory', 'https://tf-gateway.kt.com/api/v1'),
  _KnownBaseUrl('BizRouter', 'https://bizrouter.ai/api/v1'),
  _KnownBaseUrl('Cafe24 LLM Router', 'https://llm-router.cafe24.com/api/v1'),
];

/// AI 프리셋 추가/수정 화면. API 키는 저장 시 secure storage로 보내지고,
/// DB에는 참조 키만 남는다(AiPresetRepository 참고).
class AiPresetEditScreen extends StatefulWidget {
  const AiPresetEditScreen({super.key, this.presetId});

  final int? presetId;

  @override
  State<AiPresetEditScreen> createState() => _AiPresetEditScreenState();
}

class _AiPresetEditScreenState extends State<AiPresetEditScreen> {
  ColorPalette get _p => PaletteScope.of(context);
  Color get _background => _p.background;
  Color get _cardBg => _p.surface;
  Color get _borderGrey => _p.border;
  Color get _purple => _p.primary;
  Color get _textPrimary => _p.textPrimary;
  Color get _textFaint => _p.textFaint;
  Color get _mutedText => _p.textMuted;
  Color get _textSecondary => _p.textSecondary;
  late final AiPresetRepository _repository;

  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _baseUrlController = TextEditingController();
  final _baseUrlFocusNode = FocusNode();
  final _modelController = TextEditingController();
  final _modelFocusNode = FocusNode();
  final _apiKeyController = TextEditingController();
  final _temperatureController = TextEditingController(text: '1.0');
  final _topKController = TextEditingController();
  final _topPController = TextEditingController();
  final _frequencyPenaltyController = TextEditingController();
  final _presencePenaltyController = TextEditingController();
  final _maxTokensController = TextEditingController();
  final _contextLengthController = TextEditingController();
  final _minPController = TextEditingController();
  final _repetitionPenaltyController = TextEditingController();
  final _seedController = TextEditingController();
  final _stopController = TextEditingController();
  final _contextTokensController = TextEditingController();
  final _additionalSystemPromptController = TextEditingController();
  final _reasoningPrefillController = TextEditingController();

  /// null(끔) 또는 'low'/'medium'/'high'.
  String? _reasoningEffort;

  bool _reasoningPrefillEnabled = false;
  bool _hideReasoning = false;
  bool _autoRetryOnRefusal = false;
  int _refusalMaxRetries = 2;

  /// `/models`에서 가져온 모델 목록. 모델명 자동완성과 추론 지원 여부 표시에 쓴다.
  List<FetchedModelInfo> _fetchedModels = const [];
  bool _fetchingModels = false;
  String? _fetchModelsError;
  String? _autoFetchedBaseUrl;

  bool _openRouterZdrOnly = false;
  bool _openRouterExcludeChinaProviders = false;
  bool _openRouterExcludeTrainingProviders = false;
  AiEndpointFormat _endpointFormat = AiEndpointFormat.openAiCompatible;
  bool _supportsVision = false;
  bool _applyAsDefault = false;

  bool _loading = true;
  bool _saving = false;
  bool _obscureApiKey = true;


  bool get _isEditing => widget.presetId != null;
  bool get _isOpenRouter => _baseUrlController.text.toLowerCase().contains('openrouter.ai');

  /// Base URL 호스트별 추천 모델. 알려진 제공사면 모델명 입력란 자동완성을 켠다.
  static const _providerModelSuggestions = <String, List<String>>{
    'openrouter.ai': [
      'deepseek/deepseek-v3.2',
    ],
    'featherless.ai': [
      'huihui-ai/Huihui-Qwen3.8-27B-abliterated',
      'huihui-ai/Huihui-gemma-4-31B-it-abliterated-v2',
    ],
    'atlascloud.ai': [
      'deepseek-ai/deepseek-v3.2',
    ],
    'nano-gpt.com': [
      'abliteration-ai/abliterated-model-large-v2',
      'z-ai/glm-5.3-flash-uncensored',
      'xiaomi/mimo-v2.6-flash-abliterated',
      'Gemma-4-31B-Gembrain-uncensored-heretic',
    ],
    'orcarouter.ai': [
      'orcarouter/auto',
    ],
    'refuseless.com': [
      'glm-5.3-abliterated',
      'glm-5.3-flash-abliterated',
    ],
    // KT 토큰팩토리는 /models 불러오기가 안 되는 경우가 있어도 자동완성 목록은
    // 그대로 제안한다.
    'tf-gateway.kt.com': [
      'kt/midm-250-pro',
    ],
    'bizrouter.ai': [
      'openai/gpt-5',
      'anthropic/claude-opus-4.1',
      'google/gemini-2.5-pro',
    ],
    'llm-router.cafe24.com': [
      'cafe24/auto',
      'deepseek-ai/DeepSeek-V3.1',
    ],
  };

  List<String> get _modelSuggestions {
    final seen = <String>{};
    final merged = <String>[];
    final base = _baseUrlController.text.toLowerCase();
    for (final entry in _providerModelSuggestions.entries) {
      if (base.contains(entry.key)) {
        for (final m in entry.value) {
          if (seen.add(m)) merged.add(m);
        }
      }
    }
    for (final m in _fetchedModels) {
      if (seen.add(m.id)) merged.add(m.id);
    }
    return merged;
  }

  /// 입력 중인 모델명이 `/models` 메타데이터에서 추론 파라미터를 지원하는지.
  /// 메타데이터가 없으면 null(알 수 없음).
  bool? get _selectedModelReasoningSupport {
    if (_fetchedModels.isEmpty) return null;
    final query = _modelController.text.trim().toLowerCase();
    if (query.isEmpty) return null;
    for (final m in _fetchedModels) {
      if (m.id.toLowerCase() == query) return m.reasoningSupported;
    }
    return null;
  }

  /// 고가 모델 조합 감지: 모델명에 gpt+astra 또는 claude+fable이 함께 있으면
  /// (대소문자 무시) 지갑이 비명을 지른다.
  bool get _walletScreaming {
    final model = _modelController.text.toLowerCase();
    final isGptAstra = model.contains('gpt') && model.contains('astra');
    final isClaudeFable = model.contains('claude') && model.contains('fable');
    return isGptAstra || isClaudeFable;
  }

  @override
  void initState() {
    super.initState();
    _repository = AiPresetRepository(AppDatabase.instance);
    _load();
  }

  Future<void> _load() async {
    if (widget.presetId != null) {
      final preset = await _repository.getById(widget.presetId!);
      _nameController.text = preset?.name ?? '';
      _descController.text = preset?.description ?? '';
      _baseUrlController.text = preset?.baseUrl ?? '';
      _modelController.text = preset?.modelName ?? '';
      _temperatureController.text = (preset?.temperature ?? 1.0).toString();
      _topKController.text = preset?.topK?.toString() ?? '';
      _topPController.text = preset?.topP?.toString() ?? '';
      _frequencyPenaltyController.text = preset?.frequencyPenalty?.toString() ?? '';
      _presencePenaltyController.text = preset?.presencePenalty?.toString() ?? '';
      _maxTokensController.text = preset?.maxTokens?.toString() ?? '';
      _contextLengthController.text = preset?.contextLength?.toString() ?? '';
      _minPController.text = preset?.minP?.toString() ?? '';
      _repetitionPenaltyController.text = preset?.repetitionPenalty?.toString() ?? '';
      _seedController.text = preset?.seed?.toString() ?? '';
      _contextTokensController.text = preset?.contextTokens?.toString() ?? '';
      _stopController.text = preset?.stopSequences ?? '';
      _additionalSystemPromptController.text =
          preset?.additionalSystemPrompt ?? '';
      _reasoningEffort = preset?.reasoningEffort;
      _reasoningPrefillEnabled = preset?.reasoningPrefillEnabled ?? false;
      _reasoningPrefillController.text = preset?.reasoningPrefillText ?? '';
      _hideReasoning = preset?.hideReasoning ?? false;
      _autoRetryOnRefusal = preset?.autoRetryOnRefusal ?? false;
      _refusalMaxRetries = (preset?.refusalMaxRetries ?? 2).clamp(1, 5);
      _openRouterZdrOnly = preset?.openRouterZdrOnly ?? false;
      _openRouterExcludeChinaProviders = preset?.openRouterExcludeChinaProviders ?? false;
      _openRouterExcludeTrainingProviders = preset?.openRouterExcludeTrainingProviders ?? false;
      _endpointFormat = preset?.endpointFormat ?? AiEndpointFormat.openAiCompatible;
      _supportsVision = preset?.supportsVision ?? false;
      _applyAsDefault = preset?.isDefault ?? false;
      final apiKey = await _repository.readApiKey(widget.presetId!);
      if (apiKey != null) _apiKeyController.text = apiKey;
    }
    if (mounted) setState(() => _loading = false);
    // 알려진 엔드포인트면 모델 목록(과 추론 지원 여부)을 자동으로 가져온다.
    _maybeAutoFetchModels();
  }

  /// Base URL이 자동완성 목록의 알려진 엔드포인트면 `/models`를 자동으로
  /// 가져와서 모델명 자동완성과 Reasoning effort 표시에 쓴다. 같은 URL에는
  /// 한 번만 요청한다.
  Future<void> _maybeAutoFetchModels() async {
    final baseUrl = _baseUrlController.text.trim();
    if (baseUrl.isEmpty || baseUrl == _autoFetchedBaseUrl) return;
    final lower = baseUrl.toLowerCase();
    final known = _knownBaseUrls.any((e) => lower.contains(Uri.tryParse(e.url)?.host.toLowerCase() ?? e.url.toLowerCase()));
    if (!known) return;
    _autoFetchedBaseUrl = baseUrl;
    await _fetchModels(showSnackBar: false);
  }

  /// `/models`에서 모델 목록을 가져온다. [showSnackBar]가 false면(자동 조회)
  /// 실패해도 조용히 넘어간다.
  Future<void> _fetchModels({bool showSnackBar = true}) async {
    final l10n = AppLocalizations.of(context);
    final baseUrl = _baseUrlController.text.trim();
    if (baseUrl.isEmpty) return;
    setState(() {
      _fetchingModels = true;
      _fetchModelsError = null;
    });
    try {
      final models = await ModelCatalogService().fetchModels(
        baseUrl: baseUrl,
        apiKey: _apiKeyController.text.trim().isEmpty ? null : _apiKeyController.text.trim(),
      );
      if (!mounted) return;
      setState(() => _fetchedModels = models);
      if (showSnackBar && l10n != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.aiPresetFetchModelsSuccess(models.length))),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _fetchModelsError = e.toString());
      if (showSnackBar && l10n != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.aiPresetFetchModelsFailure(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _fetchingModels = false);
    }
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty ||
        _baseUrlController.text.trim().isEmpty ||
        _modelController.text.trim().isEmpty) {
      return;
    }
    setState(() => _saving = true);
    await _repository.upsert(
      id: widget.presetId,
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      baseUrl: _baseUrlController.text.trim(),
      modelName: _modelController.text.trim(),
      apiKey: _apiKeyController.text.trim().isEmpty
          ? null
          : _apiKeyController.text.trim(),
      temperature: double.tryParse(_temperatureController.text.trim()) ?? 1.0,
      topK: int.tryParse(_topKController.text.trim()),
      topP: double.tryParse(_topPController.text.trim()),
      frequencyPenalty: double.tryParse(_frequencyPenaltyController.text.trim()),
      presencePenalty: double.tryParse(_presencePenaltyController.text.trim()),
      maxTokens: int.tryParse(_maxTokensController.text.trim()),
      contextLength: int.tryParse(_contextLengthController.text.trim()),
      minP: double.tryParse(_minPController.text.trim()),
      repetitionPenalty: double.tryParse(_repetitionPenaltyController.text.trim()),
      seed: int.tryParse(_seedController.text.trim()),
      // 앞뒤 공백도 중단 문자열의 일부일 수 있어서 trim하지 않는다.
      stopSequences: _stopController.text,
      contextTokens: int.tryParse(_contextTokensController.text.trim()),
      additionalSystemPrompt: _additionalSystemPromptController.text.trim(),
      reasoningEffort: _reasoningEffort,
      hideReasoning: _hideReasoning,
      reasoningPrefillEnabled: _reasoningPrefillEnabled,
      reasoningPrefillText: _reasoningPrefillController.text.trim(),
      autoRetryOnRefusal: _autoRetryOnRefusal,
      refusalMaxRetries: _refusalMaxRetries.clamp(1, 5),
      openRouterZdrOnly: _openRouterZdrOnly,
      openRouterExcludeChinaProviders: _openRouterExcludeChinaProviders,
      openRouterExcludeTrainingProviders: _openRouterExcludeTrainingProviders,
      endpointFormat: _endpointFormat,
      supportsVision: _supportsVision,
      applyAsDefault: _applyAsDefault,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _baseUrlController.dispose();
    _baseUrlFocusNode.dispose();
    _modelController.dispose();
    _modelFocusNode.dispose();
    _apiKeyController.dispose();
    _temperatureController.dispose();
    _topKController.dispose();
    _topPController.dispose();
    _frequencyPenaltyController.dispose();
    _presencePenaltyController.dispose();
    _maxTokensController.dispose();
    _contextLengthController.dispose();
    _minPController.dispose();
    _repetitionPenaltyController.dispose();
    _seedController.dispose();
    _stopController.dispose();
    _contextTokensController.dispose();
    _additionalSystemPromptController.dispose();
    _reasoningPrefillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: _textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _isEditing
              ? l10n.aiPresetEditTitleEdit
              : l10n.aiPresetEditTitleCreate,
          style: TextStyle(
            color: _textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: _purple))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _field(
                  label: l10n.plotEditNameFieldLabel,
                  controller: _nameController,
                  hint: l10n.aiPresetNameHint,
                ),
                const SizedBox(height: 16),
                _field(
                  label: l10n.plotEditDescriptionFieldLabel,
                  controller: _descController,
                  hint: l10n.aiPresetDescHint,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                _buildEndpointFormatSelector(l10n),
                const SizedBox(height: 12),
                _openRouterSwitch(
                  label: l10n.aiPresetSupportsVisionLabel,
                  description: l10n.aiPresetSupportsVisionDescription,
                  value: _supportsVision,
                  onChanged: (v) => setState(() => _supportsVision = v),
                ),
                const SizedBox(height: 4),
                _baseUrlField(l10n),
                const SizedBox(height: 16),
                _modelNameSection(l10n),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      l10n.aiPresetApiKeyLabel,
                      style: TextStyle(
                        color: _textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.aiPresetApiKeyStorageNote,
                        style: TextStyle(
                          color: _textFaint,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => showApiKeyGuideDialog(context),
                      style: TextButton.styleFrom(
                        foregroundColor: _purple,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: const Size(0, 0),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.help_outline, size: 15),
                      label: Text(l10n.aiPresetApiKeyGuideButton, style: const TextStyle(fontSize: 12.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _apiKeyController,
                  obscureText: _obscureApiKey,
                  style: TextStyle(color: _textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: l10n.aiPresetApiKeyHint,
                    hintStyle: TextStyle(
                      color: _textFaint,
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: _cardBg,
                    contentPadding: const EdgeInsets.all(12),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureApiKey
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: _mutedText,
                        size: 18,
                      ),
                      onPressed: () =>
                          setState(() => _obscureApiKey = !_obscureApiKey),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: _borderGrey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: _purple),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.aiPresetDefaultSectionTitle,
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                _openRouterSwitch(
                  label: l10n.aiPresetApplyDefaultLabel,
                  description: l10n.aiPresetApplyDefaultDescription,
                  value: _applyAsDefault,
                  onChanged: (v) => setState(() => _applyAsDefault = v),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _field(
                        label: 'Temperature',
                        controller: _temperatureController,
                        hint: l10n.aiPresetTemperatureHint,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _field(
                        label: 'Context Length',
                        controller: _contextLengthController,
                        hint: l10n.aiPresetContextLengthHint,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildAdvancedMenu(l10n),
                AnimatedBuilder(
                  animation: _baseUrlController,
                  builder: (context, _) {
                    if (!_isOpenRouter) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: _buildOpenRouterOptions(l10n),
                    );
                  },
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _loading || _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: _purple,
                foregroundColor: _textPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n.aiPresetSaveButton,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Temperature·Context Length를 제외한 나머지 샘플링/추론/재시도 옵션을 모은
  /// 고급 메뉴. 전부 선택 사항이라 평소에는 접어둔다.
  Widget _buildAdvancedMenu(AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderGrey),
      ),
      child: ExpansionTile(
        title: Text(
          l10n.aiPresetAdvancedMenuTitle,
          style: TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          l10n.aiPresetAdvancedMenuDescription,
          style: TextStyle(color: _textFaint, fontSize: 12),
        ),
        iconColor: _purple,
        collapsedIconColor: _mutedText,
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        children: [
          Row(
            children: [
              Expanded(
                child: _field(
                  label: 'Top K',
                  controller: _topKController,
                  hint: l10n.aiPresetTopKHint,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _field(
                  label: 'Max Tokens',
                  controller: _maxTokensController,
                  hint: l10n.aiPresetMaxTokensHint,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _field(
                  label: l10n.aiPresetTopPLabel,
                  controller: _topPController,
                  hint: l10n.aiPresetTopPHint,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _field(
                  label: l10n.aiPresetFrequencyPenaltyLabel,
                  controller: _frequencyPenaltyController,
                  hint: l10n.aiPresetFrequencyPenaltyHint,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _field(
            label: l10n.aiPresetPresencePenaltyLabel,
            controller: _presencePenaltyController,
            hint: l10n.aiPresetPresencePenaltyHint,
            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
          ),
          const SizedBox(height: 6),
          Text(l10n.aiPresetSamplingDescription, style: TextStyle(color: _textFaint, fontSize: 12)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _field(
                  label: 'Min P',
                  controller: _minPController,
                  hint: l10n.aiPresetMinPHint,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _field(
                  label: 'Repetition Penalty',
                  controller: _repetitionPenaltyController,
                  hint: l10n.aiPresetRepetitionPenaltyHint,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(l10n.aiPresetExtraSamplerDescription, style: TextStyle(color: _textFaint, fontSize: 12)),
          const SizedBox(height: 16),
          _field(
            label: 'Seed',
            controller: _seedController,
            hint: l10n.aiPresetSeedHint,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          _field(
            label: l10n.aiPresetStopLabel,
            controller: _stopController,
            hint: l10n.aiPresetStopHint,
            maxLines: 4,
          ),
          const SizedBox(height: 16),
          _field(
            label: l10n.aiPresetContextTokensLabel,
            controller: _contextTokensController,
            hint: l10n.aiPresetContextTokensHint,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 6),
          Text(l10n.aiPresetContextTokensDescription, style: TextStyle(color: _textFaint, fontSize: 12)),
          const SizedBox(height: 16),
          _field(
            label: l10n.aiPresetAdditionalPromptLabel,
            controller: _additionalSystemPromptController,
            hint: l10n.aiPresetAdditionalPromptHint,
            maxLines: 4,
          ),
          const SizedBox(height: 16),
          _buildReasoningEffortSelector(l10n),
          const SizedBox(height: 8),
          _buildReasoningSupportNote(l10n),
          const SizedBox(height: 16),
          _openRouterSwitch(
            label: l10n.aiPresetReasoningPrefillLabel,
            description: l10n.aiPresetReasoningPrefillDescription,
            value: _reasoningPrefillEnabled,
            onChanged: (v) => setState(() => _reasoningPrefillEnabled = v),
          ),
          if (_reasoningPrefillEnabled) ...[
            const SizedBox(height: 8),
            _field(
              label: l10n.aiPresetReasoningPrefillLabel,
              controller: _reasoningPrefillController,
              hint: l10n.aiPresetReasoningPrefillHint,
              maxLines: 3,
            ),
          ],
          _openRouterSwitch(
            label: l10n.aiPresetHideReasoningLabel,
            description: l10n.aiPresetHideReasoningDescription,
            value: _hideReasoning,
            onChanged: (v) => setState(() => _hideReasoning = v),
          ),
          _openRouterSwitch(
            label: l10n.aiPresetAutoRetryOnRefusalLabel,
            description: l10n.aiPresetAutoRetryOnRefusalDescription,
            value: _autoRetryOnRefusal,
            onChanged: (v) => setState(() => _autoRetryOnRefusal = v),
          ),
          if (_autoRetryOnRefusal) _buildRefusalRetriesRow(l10n),
        ],
      ),
    );
  }

  /// `/models` 메타데이터로 알아낸 선택 모델의 추론 지원 여부를 한 줄로 보여준다.
  Widget _buildReasoningSupportNote(AppLocalizations l10n) {
    if (_fetchedModels.isEmpty) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _modelController,
      builder: (context, _) {
        final support = _selectedModelReasoningSupport;
        if (support == null) {
          return Text(l10n.aiPresetReasoningUnknown, style: TextStyle(color: _textFaint, fontSize: 12));
        }
        return Row(
          children: [
            Icon(
              support ? Icons.check_circle_outline : Icons.info_outline,
              size: 14,
              color: support ? _purple : _textFaint,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                support ? l10n.aiPresetReasoningSupported : l10n.aiPresetReasoningUnsupported,
                style: TextStyle(color: support ? _purple : _textFaint, fontSize: 12),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRefusalRetriesRow(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.aiPresetRefusalMaxRetriesLabel,
              style: TextStyle(color: _textPrimary, fontSize: 13.5),
            ),
          ),
          IconButton(
            onPressed: _refusalMaxRetries > 1 ? () => setState(() => _refusalMaxRetries--) : null,
            icon: const Icon(Icons.remove_circle_outline, size: 20),
            color: _purple,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
          Text('$_refusalMaxRetries', style: TextStyle(color: _textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
          IconButton(
            onPressed: _refusalMaxRetries < 5 ? () => setState(() => _refusalMaxRetries++) : null,
            icon: const Icon(Icons.add_circle_outline, size: 20),
            color: _purple,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildReasoningEffortSelector(AppLocalizations l10n) {
    final options = <String?, String>{
      null: l10n.aiPresetReasoningEffortOff,
      'low': l10n.aiPresetReasoningEffortLow,
      'medium': l10n.aiPresetReasoningEffortMedium,
      'high': l10n.aiPresetReasoningEffortHigh,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.aiPresetReasoningEffortLabel,
          style: TextStyle(color: _textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.aiPresetReasoningEffortDescription,
          style: TextStyle(color: _textFaint, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.entries.map((entry) {
            final selected = _reasoningEffort == entry.key;
            return ChoiceChip(
              label: Text(entry.value),
              selected: selected,
              onSelected: (_) => setState(() => _reasoningEffort = entry.key),
              backgroundColor: _cardBg,
              selectedColor: _purple.withValues(alpha: 0.25),
              labelStyle: TextStyle(
                color: selected ? _purple : _textSecondary,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
              side: BorderSide(color: selected ? _purple : _borderGrey),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildEndpointFormatSelector(AppLocalizations l10n) {
    final options = <AiEndpointFormat, String>{
      AiEndpointFormat.openAiCompatible: l10n.aiPresetEndpointFormatOpenAi,
      AiEndpointFormat.anthropic: l10n.aiPresetEndpointFormatAnthropic,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.aiPresetEndpointFormatLabel,
          style: TextStyle(color: _textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.aiPresetEndpointFormatDescription,
          style: TextStyle(color: _textFaint, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.entries.map((entry) {
            final selected = _endpointFormat == entry.key;
            return ChoiceChip(
              label: Text(entry.value),
              selected: selected,
              onSelected: (_) => setState(() => _endpointFormat = entry.key),
              backgroundColor: _cardBg,
              selectedColor: _purple.withValues(alpha: 0.25),
              labelStyle: TextStyle(
                color: selected ? _purple : _textSecondary,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
              side: BorderSide(color: selected ? _purple : _borderGrey),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildOpenRouterOptions(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.aiPresetOpenRouterSectionTitle,
          style: TextStyle(color: _textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.aiPresetOpenRouterSectionDescription,
          style: TextStyle(color: _textFaint, fontSize: 12),
        ),
        const SizedBox(height: 8),
        _openRouterSwitch(
          label: l10n.aiPresetOpenRouterZdrOnlyLabel,
          description: l10n.aiPresetOpenRouterZdrOnlyDescription,
          value: _openRouterZdrOnly,
          onChanged: (v) => setState(() => _openRouterZdrOnly = v),
        ),
        _openRouterSwitch(
          label: l10n.aiPresetOpenRouterExcludeChinaLabel,
          description: l10n.aiPresetOpenRouterExcludeChinaDescription,
          value: _openRouterExcludeChinaProviders,
          onChanged: (v) => setState(() => _openRouterExcludeChinaProviders = v),
        ),
        _openRouterSwitch(
          label: l10n.aiPresetOpenRouterExcludeTrainingLabel,
          description: l10n.aiPresetOpenRouterExcludeTrainingDescription,
          value: _openRouterExcludeTrainingProviders,
          onChanged: (v) => setState(() => _openRouterExcludeTrainingProviders = v),
        ),
      ],
    );
  }

  Widget _openRouterSwitch({
    required String label,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
      activeThumbColor: _purple,
      title: Text(label, style: TextStyle(color: _textPrimary, fontSize: 13.5)),
      subtitle: Text(description, style: TextStyle(color: _textFaint, fontSize: 11.5)),
    );
  }

  /// 모델명 입력 섹션. Base URL이 알려진 제공사면 추천 모델 자동완성을 켜고,
  /// `/models`에서 가져온 목록도 함께 제안한다. 아래에는 가져오기 상태와 고가
  /// 모델 조합 경고가 붙는다.
  Widget _modelNameSection(AppLocalizations l10n) {
    return AnimatedBuilder(
      animation: _baseUrlController,
      builder: (context, _) {
        final suggestions = _modelSuggestions;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildModelFetchRow(l10n),
            const SizedBox(height: 8),
            if (suggestions.isEmpty)
              _field(
                label: l10n.aiPresetModelNameLabel,
                controller: _modelController,
                hint: l10n.aiPresetModelNameHint,
              )
            else ...[
              Text(
                l10n.aiPresetModelNameLabel,
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              RawAutocomplete<String>(
                textEditingController: _modelController,
                focusNode: _modelFocusNode,
                optionsBuilder: (value) {
                  final query = value.text.trim().toLowerCase();
                  if (query.isEmpty) return suggestions;
                  return suggestions
                      .where((m) =>
                          m.toLowerCase().contains(query) &&
                          m.toLowerCase() != query)
                      .toList();
                },
                displayStringForOption: (option) => option,
                onSelected: (selection) {
                  _modelController.text = selection;
                  _modelController.selection =
                      TextSelection.collapsed(offset: selection.length);
                },
                fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                  return TextField(
                    controller: controller,
                    focusNode: focusNode,
                    onSubmitted: (_) => onFieldSubmitted(),
                    style: TextStyle(color: _textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: l10n.aiPresetModelNameHint,
                      hintStyle: TextStyle(color: _textFaint, fontSize: 13),
                      filled: true,
                      fillColor: _cardBg,
                      contentPadding: const EdgeInsets.all(12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: _borderGrey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: _purple),
                      ),
                    ),
                  );
                },
                optionsViewBuilder: (context, onSelected, options) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      color: _cardBg,
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: _borderGrey),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 240),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          shrinkWrap: true,
                          itemCount: options.length,
                          itemBuilder: (context, index) {
                            final option = options.elementAt(index);
                            final highlighted =
                                index == AutocompleteHighlightedOption.of(context);
                            return InkWell(
                              onTap: () => onSelected(option),
                              child: Container(
                                color: highlighted
                                    ? _purple.withValues(alpha: 0.15)
                                    : Colors.transparent,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                child: Text(
                                  option,
                                  style: TextStyle(
                                    color: _textPrimary,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
            _buildModelFetchStatus(l10n),
            // 고가 모델 조합(gpt+astra, claude+fable)이면 입력 아래에 경고.
            AnimatedBuilder(
              animation: _modelController,
              builder: (context, _) {
                if (!_walletScreaming) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: _p.danger, size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          l10n.aiPresetWalletWarning,
                          style: TextStyle(color: _p.danger, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  /// 모델명 위에 붙는 `/models` 가져오기 버튼 줄. 가져온 목록은 자동완성에 합쳐지고,
  /// 추론 지원 여부 표시에도 쓴다.
  Widget _buildModelFetchRow(AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.aiPresetFetchModelsHint,
            style: TextStyle(color: _textFaint, fontSize: 11.5),
          ),
        ),
        TextButton.icon(
          onPressed: _fetchingModels ? null : () => _fetchModels(),
          style: TextButton.styleFrom(
            foregroundColor: _purple,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: const Size(0, 0),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: _fetchingModels
              ? const SizedBox(width: 13, height: 13, child: CircularProgressIndicator(strokeWidth: 1.5))
              : const Icon(Icons.cloud_download_outlined, size: 15),
          label: Text(
            _fetchingModels ? l10n.aiPresetFetchModelsLoading : l10n.aiPresetFetchModelsButton,
            style: const TextStyle(fontSize: 12.5),
          ),
        ),
      ],
    );
  }

  /// 가져오기 결과 한 줄(개수/실패 원인). 아직 가져오지 않았으면 숨긴다.
  Widget _buildModelFetchStatus(AppLocalizations l10n) {
    if (_fetchingModels) return const SizedBox.shrink();
    if (_fetchModelsError != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 6, left: 4),
        child: Text(
          _fetchModelsError!,
          style: TextStyle(color: _p.danger, fontSize: 12),
        ),
      );
    }
    if (_fetchedModels.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(
        l10n.aiPresetFetchModelsSuccess(_fetchedModels.length),
        style: TextStyle(color: _textFaint, fontSize: 12),
      ),
    );
  }

  /// Base URL 입력 필드. 포커스를 얻으면 알려진 제공사를 입력에 맞춰 제안하고,
  /// 항목을 고르면 전체 URL을 채운다.
  Widget _baseUrlField(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Base URL',
          style: TextStyle(
            color: _textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        RawAutocomplete<_KnownBaseUrl>(
          textEditingController: _baseUrlController,
          focusNode: _baseUrlFocusNode,
          displayStringForOption: (option) => option.url,
          optionsBuilder: (value) {
            final query = value.text.trim().toLowerCase();
            if (query.isEmpty) return _knownBaseUrls;
            return _knownBaseUrls
                .where(
                  (e) =>
                      // 이미 URL 전체를 정확히 입력했다면 제안을 숨긴다.
                      e.url.toLowerCase() != query &&
                      (e.name.toLowerCase().contains(query) ||
                          e.url.toLowerCase().contains(query)),
                )
                .toList();
          },
          onSelected: (selection) {
            _baseUrlController.text = selection.url;
            _baseUrlController.selection = TextSelection.collapsed(offset: selection.url.length);
            _maybeAutoFetchModels();
          },
          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
            // controller/focusNode는 위에서 넘긴 것과 동일한 인스턴스다.
            return TextField(
              controller: controller,
              focusNode: focusNode,
              onSubmitted: (_) => onFieldSubmitted(),
              style: TextStyle(color: _textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: l10n.aiPresetBaseUrlHint,
                hintStyle: TextStyle(color: _textFaint, fontSize: 13),
                filled: true,
                fillColor: _cardBg,
                contentPadding: const EdgeInsets.all(12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: _borderGrey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: _purple),
                ),
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                color: _cardBg,
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: _borderGrey),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final option = options.elementAt(index);
                      final highlighted =
                          index == AutocompleteHighlightedOption.of(context);
                      return InkWell(
                        onTap: () => onSelected(option),
                        child: Container(
                          color: highlighted
                              ? _purple.withValues(alpha: 0.15)
                              : Colors.transparent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                option.name,
                                style: TextStyle(
                                  color: _textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                option.url,
                                style: TextStyle(color: _textFaint, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    String? hint,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: _textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: TextStyle(color: _textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: _textFaint, fontSize: 13),
            filled: true,
            fillColor: _cardBg,
            contentPadding: const EdgeInsets.all(12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: _borderGrey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: _purple),
            ),
          ),
        ),
      ],
    );
  }
}
