import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/ai/ai_chat_service.dart';
import '../data/ai/image_gen_client.dart';
import '../data/ai/message_format_parser.dart';
import '../data/ai/prompt_builder.dart';
import '../data/ai/snapshot_settings_store.dart';
import '../data/chat_image_preferences.dart';
import '../data/ai/prompt_macros.dart';
import '../data/chat_transfer/chat_transfer_service.dart';
import '../data/db/database.dart';
import '../data/korean_josa.dart';
import '../data/local_image_store.dart';
import '../data/repositories/ai_preset_repository.dart';
import '../data/repositories/character_repository.dart';
import '../data/repositories/chat_memory_repository.dart';
import '../data/repositories/chat_message_repository.dart';
import '../data/repositories/chat_session_repository.dart';
import '../data/repositories/chat_turn_repository.dart';
import '../data/repositories/conversation_profile_repository.dart';
import '../data/repositories/plot_conversation_profile_repository.dart';
import '../data/repositories/plot_repository.dart';
import '../data/plugins/plot_plugin_settings.dart';
import '../data/plugins/plugin_prompt.dart';
import '../data/plugins/plugin_state.dart';
import '../data/repositories/plot_ending_repository.dart';
import '../data/repositories/plugin_state_repository.dart';
import '../l10n/app_localizations.dart';
import '../widgets/plugins/chat_plugin_widgets.dart';
import '../widgets/plugins/plugin_ui.dart';
import '../widgets/chat_note_sheets.dart';
import '../main.dart';
import '../widgets/formatted_message_text.dart';
import '../widgets/local_avatar.dart';
import '../widgets/start_fresh_dialog.dart';
import '../widgets/start_fresh_from_here_dialog.dart';
import 'ai_preset_screen.dart';
import 'conversation_profile_edit_screen.dart';
import 'resume_conversations_screen.dart';
import 'snapshot_settings_screen.dart';
import '../data/theme/color_palette.dart';
import '../data/theme/palette_scope.dart';

/// 캐릭터 채팅 화면. 세션(sessionId)에 연결된 실제 메시지를
/// 로컬 DB(Drift)에서 스트리밍하고, 유저가 입력한 메시지를 저장한다.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.sessionId});

  final int sessionId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  ColorPalette get _p => PaletteScope.of(context);
  Color get _bubbleGrey => _p.surfaceAlt;
  Color get _bubblePurple => _p.primary;
  Color get _pillGrey => _p.surfaceAlt;
  Color get _mutedText => _p.textMuted;
  Color get _cardBg => _p.surface;
  Color get _textPrimary => _p.textPrimary;
  Color get _textFaint => _p.textFaint;
  Color get _borderGrey => _p.border;
  Color get _background => _p.background;
  Color get _textSecondary => _p.textSecondary;
  Color get _textGhost => _p.textGhost;
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _inputController = TextEditingController();

  late final ChatMessageRepository _messageRepo;
  late final ChatSessionRepository _sessionRepo;
  late final ChatTurnRepository _turnRepo;
  late final AiPresetRepository _presetRepo;
  late final PlotRepository _plotRepo;
  late final ConversationProfileRepository _profileRepo;
  late final PlotConversationProfileRepository _plotProfileRepo;
  late final CharacterRepository _characterRepo;
  late final ChatMemoryRepository _memoryRepo;
  late final AiChatService _aiChatService;
  late final ChatTransferService _chatTransferService;
  late final PluginStateRepository _pluginRepo;
  late final PlotEndingRepository _endingRepo;
  late final Stream<Map<PluginStateKey, PluginState>> _pluginRecords;
  final ImageGenClient _imageGenClient = ImageGenClient();
  final SnapshotSettingsStore _snapshotSettingsStore = SnapshotSettingsStore();
  final LocalImageStore _localImageStore = LocalImageStore();

  int? _plotId;
  String _plotTitle = '';
  int? _profileId;
  String _profileName = '유저';
  String? _profileImagePath;
  String _profileDescription = '';
  AiPreset? _selectedPreset;
  List<Character> _characters = const [];
  bool _loading = true;
  bool _hasAuthorNote = false;
  bool _generating = false;
  bool _snapshotting = false;
  String _streamingText = '';
  String _reasoningText = '';
  AiGenerationCancelToken? _cancelToken;

  /// 플롯 편집 > 플러그인 탭에서 켠 플러그인과 인트로 버전별 초기 상태.
  PlotPluginSettings _pluginSettings = const PlotPluginSettings();
  List<IntroPluginSetup> _introSetups = const [];
  int? _introTurnId;
  bool _endingAutoSuggest = true;

  /// 마지막으로 화면에 그린 플러그인 상태. '+' 메뉴의 티어 리스트/러브라인 시트가 쓴다.
  PluginState _latestPluginState = const PluginState();

  /// 재시도 중인 턴 id. 새 버전이 완성될 때까지 이 턴의 기존 말풍선은 화면에서 미리 감춘다.
  int? _retryingTurnId;

  /// 이어쓰는 중인 턴 id. 첫 글자가 올 때까지는 원래 답변을 그대로 보여준다.
  int? _continuingTurnId;

  /// 화면을 열었을 때 맨 마지막 메시지로 한 번만 점프하기 위한 컨트롤러/플래그.
  final ScrollController _timelineScrollController = ScrollController();
  bool _scrolledToLatestOnce = false;


  @override
  void initState() {
    super.initState();
    final db = AppDatabase.instance;
    _messageRepo = ChatMessageRepository(db);
    _sessionRepo = ChatSessionRepository(db);
    _turnRepo = ChatTurnRepository(db);
    _presetRepo = AiPresetRepository(db);
    _plotRepo = PlotRepository(db);
    _profileRepo = ConversationProfileRepository(db);
    _plotProfileRepo = PlotConversationProfileRepository(db);
    _characterRepo = CharacterRepository(db);
    _memoryRepo = ChatMemoryRepository(db);
    _aiChatService = AiChatService(db: db);
    _chatTransferService = ChatTransferService(db);
    _pluginRepo = PluginStateRepository(db);
    _endingRepo = PlotEndingRepository(db);
    _pluginRecords = _pluginRepo.watchSession(widget.sessionId);
    _loadSessionContext();
  }

  Future<void> _loadSessionContext() async {
    final session = await _sessionRepo.getById(widget.sessionId);
    if (session == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final plot = await _plotRepo.getById(session.plotId);
    _characters = await _characterRepo.getByPlot(session.plotId);
    _pluginSettings = PlotPluginSettings.fromJsonString(plot?.pluginSettings);
    _introSetups = await _pluginRepo.introSetupsFor(session.plotId);
    _introTurnId = (await _pluginRepo.introTurnOf(widget.sessionId))?.id;
    _endingAutoSuggest = session.endingAutoSuggest;
    if (session.presetId != null) {
      _selectedPreset = await _presetRepo.getById(session.presetId!);
    } else {
      // 예전에 만들어져 프리셋이 안 붙어있는 세션은 기본 프리셋으로 채우고, 세션에도
      // 저장해 다음부터는 바로 불러오게 한다 - 프로필 폴백과 동일한 패턴.
      final defaultPreset = await _presetRepo.getDefault();
      if (defaultPreset != null) {
        _selectedPreset = defaultPreset;
        await _sessionRepo.setPreset(widget.sessionId, defaultPreset.id);
      }
    }
    if (session.plotConversationProfileId != null) {
      final profile = await _plotProfileRepo.getById(
        session.plotConversationProfileId!,
      );
      if (profile != null) {
        // 전역 프로필 목록(마이페이지/프로필 변경 시트)과는 별개의 id 공간이라, 거기서
        // '선택됨' 체크가 우연히 겹치지 않도록 _profileId는 비워 둔다.
        _profileId = null;
        _profileName = await _plotProfileRepo.resolveDisplayName(profile);
        _profileImagePath = profile.imagePath;
        _profileDescription = profile.description;
      }
    } else if (session.conversationProfileId != null) {
      final profile = await _profileRepo.getById(
        session.conversationProfileId!,
      );
      if (profile != null) {
        _profileId = profile.id;
        _profileName = profile.name;
        _profileImagePath = profile.imagePath;
        _profileDescription = profile.description;
      }
    } else {
      // 예전에 만들어져 프로필이 안 붙어있는 세션은 기본 프로필로 채워서 앞으로는 '유저'로
      // 뜨지 않게 하고, 세션에도 그대로 저장해 다음부터는 바로 불러오게 한다.
      final defaultProfile = await _profileRepo.getDefault();
      if (defaultProfile != null) {
        _profileId = defaultProfile.id;
        _profileName = defaultProfile.name;
        _profileImagePath = defaultProfile.imagePath;
        _profileDescription = defaultProfile.description;
        await _sessionRepo.setConversationProfile(
          widget.sessionId,
          defaultProfile.id,
        );
      }
    }
    if (mounted) {
      setState(() {
        _plotId = session.plotId;
        _plotTitle = plot?.title ?? '';
        _hasAuthorNote = session.authorNote.isNotEmpty;
        _loading = false;
      });
    }
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _generating) return;
    _inputController.clear();
    await _messageRepo.send(
      sessionId: widget.sessionId,
      senderType: MessageSender.user,
      content: PromptMacros.resolve(text, pickSeed: widget.sessionId),
    );
    await _generateAiReply();
  }

  Future<void> _generateAiReply() async {
    await _withPreset(
      (preset, plotId, cancelToken) => _aiChatService.generateReply(
        sessionId: widget.sessionId,
        plotId: plotId,
        preset: preset,
        userProfileName: _profileName,
        userProfileDescription: _profileDescription,
        onDelta: _onDelta,
        onReasoning: _onReasoning,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<void> _retryTurn(int turnId) async {
    setState(() => _retryingTurnId = turnId);
    try {
      await _withPreset(
        (preset, plotId, cancelToken) => _aiChatService.retryReply(
          sessionId: widget.sessionId,
          plotId: plotId,
          preset: preset,
          userProfileName: _profileName,
          userProfileDescription: _profileDescription,
          turnId: turnId,
          onDelta: _onDelta,
          onReasoning: _onReasoning,
          cancelToken: cancelToken,
        ),
      );
    } finally {
      if (mounted) setState(() => _retryingTurnId = null);
    }
  }

  /// '이어쓰기'. 미리보기에는 원래 답변까지 포함된 전체 글이 온다.
  Future<void> _continueTurn(int turnId) async {
    setState(() => _continuingTurnId = turnId);
    try {
      await _withPreset(
        (preset, plotId, cancelToken) => _aiChatService.continueReply(
          sessionId: widget.sessionId,
          plotId: plotId,
          preset: preset,
          userProfileName: _profileName,
          userProfileDescription: _profileDescription,
          turnId: turnId,
          onDelta: _onDelta,
          onReasoning: _onReasoning,
          cancelToken: cancelToken,
        ),
      );
    } finally {
      if (mounted) setState(() => _continuingTurnId = null);
    }
  }

  Future<void> _reviseTurn(int turnId, String instruction) async {
    await _withPreset(
      (preset, plotId, cancelToken) => _aiChatService.reviseReply(
        sessionId: widget.sessionId,
        plotId: plotId,
        preset: preset,
        userProfileName: _profileName,
        userProfileDescription: _profileDescription,
        turnId: turnId,
        instruction: instruction,
        onDelta: _onDelta,
        onReasoning: _onReasoning,
        cancelToken: cancelToken,
      ),
    );
  }

  void _onDelta(String accumulated) {
    if (mounted) setState(() => _streamingText = accumulated);
  }

  void _onReasoning(String reasoningDelta) {
    if (_selectedPreset?.hideReasoning == true) return;
    if (mounted) setState(() => _reasoningText += reasoningDelta);
  }

  Future<void> _withPreset(
    Future<void> Function(AiPreset preset, int plotId, AiGenerationCancelToken cancelToken) action,
  ) async {
    final preset = _selectedPreset;
    final plotId = _plotId;
    if (preset == null || plotId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.chatSelectPresetFirstMessage,
            ),
          ),
        );
      }
      return;
    }
    final cancelToken = AiGenerationCancelToken();
    setState(() {
      _generating = true;
      _streamingText = '';
      _reasoningText = '';
      _cancelToken = cancelToken;
    });
    try {
      await action(preset, plotId, cancelToken);
    } catch (e) {
      if (mounted && !cancelToken.isCancelled) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.chatGenerateFailureMessage(e),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _generating = false;
          _streamingText = '';
          _reasoningText = '';
          _cancelToken = null;
        });
      }
    }
  }

  /// 답변 생성 중 전송 버튼이 바뀐 중지 버튼을 눌렀을 때. 지금까지 받은 부분 응답은
  /// [AiChatService]가 최종 메시지로 그대로 저장한다.
  void _cancelGeneration() {
    _cancelToken?.cancel();
  }

  /// 왼쪽 드래그/'<' 버튼은 항상 이전 버전으로. 오른쪽 드래그/'>' 버튼은 다음 버전으로
  /// 넘기되, 이미 마지막 버전이면 [allowGenerateNext]일 때만 재시도로 새 버전을 만든다.
  /// (인트로 턴은 AI 재시도 대상이 아니라서 false로 막는다.)
  Future<void> _navigateVersion(
    ChatTurn turn,
    int delta,
    int versionCount, {
    required bool allowGenerateNext,
  }) async {
    final newIndex = turn.activeVersionIndex + delta;
    if (newIndex < 0) return;
    if (newIndex >= versionCount) {
      if (!allowGenerateNext) return;
      await _retryTurn(turn.id);
      return;
    }
    await _turnRepo.setActiveVersion(turn.id, newIndex);
  }

  /// 세션에서 유저 메시지가 하나도 나오기 전의 턴(들)은 인트로다. 이 턴들에서는
  /// AI 수정/재시도를 숨긴다.
  Set<int> _introTurnIds(List<ChatTimelineItem> items) {
    final ids = <int>{};
    var seenUserMessage = false;
    for (final item in items) {
      if (item.turn == null) {
        seenUserMessage = true;
        continue;
      }
      if (!seenUserMessage) ids.add(item.turn!.id);
    }
    return ids;
  }

  int? _lastTurnId(List<ChatTimelineItem> items) {
    for (final item in items.reversed) {
      if (item.turn != null) return item.turn!.id;
    }
    return null;
  }

  void _showSuggestionsSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final preset = _selectedPreset;
    final plotId = _plotId;
    if (preset == null || plotId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.chatSelectPresetFirstMessage)),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: _cardBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => _SuggestionsSheet(
        onGenerate: () => _aiChatService.generateSuggestions(
          sessionId: widget.sessionId,
          plotId: plotId,
          preset: preset,
          userProfileName: _profileName,
        ),
        onUseSuggestion: (text) {
          Navigator.of(sheetContext).pop();
          _inputController.text = text;
          _inputController.selection = TextSelection.collapsed(
            offset: text.length,
          );
        },
        onSendSuggestion: (text) {
          Navigator.of(sheetContext).pop();
          _inputController.text = text;
          _sendMessage();
        },
      ),
    );
  }

  /// 채팅의 스냅샷 버튼. 지금까지의 장면을 AI가 묘사문으로 요약하고, 마이페이지 >
  /// 스냅샷 설정에서 고른 엔드포인트로 이미지를 생성해서 채팅에 그림 말풍선으로 추가한다.
  Future<void> _generateSnapshot() async {
    final l10n = AppLocalizations.of(context)!;
    final preset = _selectedPreset;
    final plotId = _plotId;
    if (preset == null || plotId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.chatSelectPresetFirstMessage)),
      );
      return;
    }
    final settings = await _snapshotSettingsStore.read();
    if (settings == null || !settings.isConfigured) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.chatSnapshotNotConfiguredMessage),
          action: SnackBarAction(
            label: l10n.myPageSnapshotSettingsButton,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const SnapshotSettingsScreen(),
                ),
              );
            },
          ),
        ),
      );
      return;
    }

    setState(() => _snapshotting = true);
    try {
      final prompt = await _aiChatService.summarizeSceneForSnapshot(
        sessionId: widget.sessionId,
        plotId: plotId,
        preset: preset,
        userProfileName: _profileName,
      );
      final bytes = await _imageGenClient.generate(
        settings: settings,
        prompt: prompt,
      );
      final path = await _localImageStore.saveBytes('snapshot', bytes);
      await _messageRepo.send(
        sessionId: widget.sessionId,
        senderType: MessageSender.image,
        content: path,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.chatSnapshotFailureMessage(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _snapshotting = false);
    }
  }

  Future<void> _openReviseDialog(int turnId) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final instruction = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _cardBg,
        title: Text(
          l10n.chatReviseDialogTitle,
          style: TextStyle(color: _textPrimary),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          style: TextStyle(color: _textPrimary),
          decoration: InputDecoration(
            hintText: l10n.chatReviseDialogHint,
            hintStyle: TextStyle(color: _textFaint),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: _borderGrey),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: _bubblePurple),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              l10n.commonCancel,
              style: TextStyle(color: _mutedText),
            ),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(
              l10n.chatReviseConfirmButton,
              style: TextStyle(color: _bubblePurple),
            ),
          ),
        ],
      ),
    );
    if (instruction == null || instruction.isEmpty) return;
    await _reviseTurn(turnId, instruction);
  }

  Future<void> _editTurn(ChatTurn turn) async {
    final plotId = _plotId;
    if (plotId == null) return;
    final versionMessages = await _turnRepo.getVersionMessages(
      turn.id,
      turn.activeVersionIndex,
    );
    final rawText = PromptBuilder.reconstructRawText(
      messages: versionMessages,
      characters: _characters,
    );
    final controller = TextEditingController(text: rawText);
    if (!mounted) return;
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: _cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                maxLines: 10,
                minLines: 4,
                autofocus: true,
                style: TextStyle(color: _textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: _background,
                  contentPadding: const EdgeInsets.all(12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: _borderGrey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: _bubblePurple),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: Icon(Icons.close, color: _mutedText),
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                  IconButton(
                    icon: Icon(Icons.check_circle, color: _bubblePurple),
                    onPressed: () =>
                        Navigator.of(dialogContext).pop(controller.text),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;
    await _aiChatService.applyManualEdit(
      turnId: turn.id,
      plotId: plotId,
      activeVersionIndex: turn.activeVersionIndex,
      editedRawText: result,
    );
  }

  Character? _findCharacter(int? characterId) {
    if (characterId == null) return null;
    final match = _characters.where((c) => c.id == characterId);
    return match.isEmpty ? null : match.first;
  }

  /// 스트리밍 미리보기용: 아직 저장되지 않은 세그먼트의 화자 이름으로 캐릭터를 찾는다.
  /// [AiChatService._matchCharacter]와 같은 완화된(포함 관계도 허용) 매칭을 쓴다.
  Character? _findCharacterByName(String? speakerName) {
    final normalized = speakerName?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) return null;
    for (final c in _characters) {
      if (c.name.trim().toLowerCase() == normalized) return c;
    }
    for (final c in _characters) {
      final name = c.name.trim().toLowerCase();
      if (name.isEmpty) continue;
      if (normalized.contains(name) || name.contains(normalized)) return c;
    }
    return null;
  }

  /// AI 응답(또는 인트로 원문)에 그대로 저장된 `{{user}}` 자리표시자를 지금 대화 프로필
  /// 이름으로 바꿔서 보여준다. 프로필을 나중에 바꿔도 예전 메시지가 그 이름으로 다시
  /// 렌더링된다. 조사 매크로 해석은 `{{char}}`까지 함께 치환된 뒤 한 번만 해야 하므로
  /// 여기서는 하지 않는다 - 호출부에서 `_resolveJosa`로 마무리한다.
  String _substituteUser(String content) =>
      content.replaceAll('{{user}}', _profileName);

  /// `{{user}}`와 대칭으로, AI가 캐릭터 말풍선 안에 `{{char}}`를 남겼다면 그 말풍선을
  /// 말하는 캐릭터 자신의 이름으로 바꿔서 보여준다.
  String _substituteChar(String content, String characterName) =>
      content.replaceAll('{{char}}', characterName);

  /// `{{user}}`/`{{char}}`가 전부 실제 이름으로 치환된 뒤 마지막에 한 번만 호출해서
  /// 조사 매크로(`[을;를]` 등)를 풀어준다.
  String _resolveJosa(String content) => KoreanJosaMacro.resolve(content);

  // ── 플러그인 ──────────────────────────────────────────────

  /// 타임라인 + 저장된 스냅샷으로 지금 플러그인 상태를 계산한다.
  PluginState _resolvePluginState(List<ChatTimelineItem> items, Map<PluginStateKey, PluginState> records) {
    var introIndex = 0;
    for (final item in items) {
      if (item.turn != null && item.turn!.id == _introTurnId) {
        introIndex = item.turn!.activeVersionIndex;
        break;
      }
    }
    return PluginTimelineResolver.resolve(
      turns: PluginTimelineResolver.turnsOf(items),
      records: records,
      initial: PluginStateRepository.initialFrom(_introSetups, introIndex),
    ).state;
  }

  /// 티어 리스트/러브라인에 적힌 이름 → 화면 이름과 아바타. `{{user}}`는 지금 대화 프로필이다.
  PluginMember _lookupMember(String raw) {
    if (raw.trim() == pluginUserToken || pluginNamesMatch(raw, _profileName)) {
      return PluginMember(name: _profileName, imagePath: _profileImagePath);
    }
    final character = _findCharacterByName(raw);
    return PluginMember(name: character?.name ?? raw.trim(), imagePath: character?.imagePath);
  }

  List<PluginMenuEntry> _pluginMenuEntries(AppLocalizations l10n) => [
        if (_pluginSettings.endingEnabled)
          PluginMenuEntry(icon: Icons.auto_stories_outlined, label: l10n.pluginEndingTitle, onTap: _openEndingSheet),
        if (_pluginSettings.questEnabled)
          PluginMenuEntry(icon: Icons.flag_outlined, label: l10n.pluginQuestTitle, onTap: _openQuestSheet),
        if (_pluginSettings.tierListEnabled)
          PluginMenuEntry(
            icon: Icons.leaderboard_outlined,
            label: l10n.pluginTierListTitle,
            onTap: () => showTierListSheet(context, tierList: _latestPluginState.tierList, lookup: _lookupMember),
          ),
        if (_pluginSettings.lovelineEnabled)
          PluginMenuEntry(
            icon: Icons.favorite_border,
            label: l10n.pluginLovelineTitle,
            onTap: () => showLovelineSheet(context, love: _latestPluginState.love, lookup: _lookupMember),
          ),
      ];

  void _openQuestSheet() {
    final plotId = _plotId;
    if (plotId == null) return;
    showQuestSheet(
      context,
      initial: _latestPluginState,
      states: _pluginRepo
          .watchSession(widget.sessionId)
          .asyncMap((_) async => (await _pluginRepo.stateBefore(sessionId: widget.sessionId, plotId: plotId)).state),
      onRemove: (quest) => _pluginRepo.updateCurrent(
        sessionId: widget.sessionId,
        plotId: plotId,
        mutate: (state) => state.copyWith(
          quests: state.quests.where((q) => q.done || !pluginNamesMatch(q.title, quest.title)).toList(),
        ),
      ),
    );
  }

  void _openEndingSheet({bool autoStart = false}) {
    final plotId = _plotId;
    if (plotId == null) return;
    showEndingSheet(
      context,
      plotId: plotId,
      plotTitle: _plotTitle,
      autoStart: autoStart,
      onFinishStory: _finishStory,
    );
  }

  /// '이야기 마무리하기'. 엔딩을 만들어 엔딩 모음에 저장하고 엔딩 카드를 보여준다. 에필로그
  /// 이후부터 이어가기를 고르면 에필로그를 나레이션 턴으로 대화에 덧붙인다. 이어하기 중 하나를
  /// 골랐으면(대화로 돌아가면) 엔딩 시트도 닫도록 true를 돌려준다.
  Future<bool> _finishStory() async {
    final l10n = AppLocalizations.of(context)!;
    final preset = _selectedPreset;
    final plotId = _plotId;
    if (preset == null || plotId == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.chatSelectPresetFirstMessage)));
      return false;
    }
    try {
      final draft = await _aiChatService.generateEnding(
        sessionId: widget.sessionId,
        plotId: plotId,
        preset: preset,
        userProfileName: _profileName,
        userProfileDescription: _profileDescription,
      );
      final endingId = await _endingRepo.add(
        plotId: plotId,
        sessionId: widget.sessionId,
        title: draft.title,
        summary: draft.summary,
        epilogue: draft.epilogue,
        tone: draft.tone,
      );
      final ending = await _endingRepo.getById(endingId);
      if (ending == null || !mounted) return false;
      final choice = await Navigator.of(context).push<EndingContinueChoice>(
        MaterialPageRoute(
          builder: (_) => EndingCardScreen(ending: ending, plotTitle: _plotTitle, showContinueOptions: true),
        ),
      );
      if (choice == EndingContinueChoice.afterEpilogue) {
        final turnId = await _turnRepo.createTurn(widget.sessionId);
        await _turnRepo.addVersionMessages(
          sessionId: widget.sessionId,
          turnId: turnId,
          versionIndex: 0,
          segments: [ParsedSpeechSegment(senderType: MessageSender.narrator, content: ending.epilogue)],
          resolveCharacterId: (_) => null,
        );
      }
      return choice != null;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.pluginEndingFailure(e))));
      }
      return false;
    }
  }

  Future<void> _rollDice(ChatTurn turn) async {
    final roll = Random().nextInt(20) + 1;
    await _pluginRepo.updateRecord(
      sessionId: widget.sessionId,
      turnId: turn.id,
      versionIndex: turn.activeVersionIndex,
      mutate: (record) => record.dice == null
          ? record
          : record.copyWith(dice: record.dice!.copyWith(roll: roll, rollCount: record.dice!.rollCount + 1)),
    );
  }

  /// 굴린 결과를 받아들이면 결과를 유저 메시지로 보내 이야기를 이어간다. 입력창에 쓰던 글이
  /// 있으면 결과 아래에 함께 붙인다.
  Future<void> _acceptDice(ChatTurn turn, DiceRequestState dice) async {
    if (dice.roll == null || _generating) return;
    final l10n = AppLocalizations.of(context)!;
    await _pluginRepo.updateRecord(
      sessionId: widget.sessionId,
      turnId: turn.id,
      versionIndex: turn.activeVersionIndex,
      mutate: (record) => record.copyWith(dice: record.dice?.copyWith(resolved: true)),
    );
    final result = PluginLabels.diceResultMessage(l10n, dice, diceResultMarker);
    final typed = _inputController.text.trim();
    _inputController.text = typed.isEmpty ? result : '$result\n$typed';
    await _sendMessage();
  }

  Future<void> _dismissEndingSuggestion(ChatTurn turn) {
    return _pluginRepo.updateRecord(
      sessionId: widget.sessionId,
      turnId: turn.id,
      versionIndex: turn.activeVersionIndex,
      mutate: (record) => record.copyWith(endingDismissed: true),
    );
  }

  /// 턴의 마지막 말풍선 아래에 붙는 플러그인 표시(알림, 주사위 카드, 엔딩 제안).
  List<Widget> _buildTurnPluginWidgets(
    ChatTimelineItem item,
    Map<PluginStateKey, PluginState> records,
    int? lastTurnId,
  ) {
    final turn = item.turn;
    if (turn == null || !_pluginSettings.anyEnabled) return const [];
    final record = records[(turnId: turn.id, versionIndex: turn.activeVersionIndex)];
    if (record == null) return const [];
    final isLast = turn.id == lastTurnId && !_generating;
    final dice = record.dice;
    return [
      for (final notice in record.notices) PluginNoticeLine(notice: notice, lookup: _lookupMember),
      if (dice != null && _pluginSettings.diceEnabled)
        Padding(
          padding: const EdgeInsets.only(left: 40, top: 8),
          child: DiceCheckCard(
            key: ValueKey('dice-${turn.id}-${turn.activeVersionIndex}'),
            dice: dice,
            theme: _pluginSettings.diceTheme,
            skipped: turn.id != lastTurnId,
            onRoll: isLast && !dice.resolved ? () => _rollDice(turn) : null,
            onAccept: isLast && !dice.resolved ? () => _acceptDice(turn, dice) : null,
          ),
        ),
      if (_pluginSettings.endingEnabled && record.endingSuggested && !record.endingDismissed && isLast)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: EndingSuggestCard(
            onView: () => _openEndingSheet(autoStart: true),
            onContinue: () => _dismissEndingSuggestion(turn),
          ),
        ),
    ];
  }

  @override
  void dispose() {
    _inputController.dispose();
    _timelineScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(context),
      endDrawer: _buildChatMenuDrawer(context),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: _bubblePurple))
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: StreamBuilder<Map<PluginStateKey, PluginState>>(
                      stream: _pluginRecords,
                      builder: (context, recordSnapshot) => StreamBuilder<List<ChatTimelineItem>>(
                      stream: _turnRepo.watchTimeline(widget.sessionId),
                      builder: (context, snapshot) {
                        final allItems = snapshot.data ?? const [];
                        final pluginRecords = recordSnapshot.data ?? const <PluginStateKey, PluginState>{};
                        final pluginState = _resolvePluginState(allItems, pluginRecords);
                        _latestPluginState = pluginState;
                        // 재시도 중인 턴은 새 버전이 완성될 때까지 기존 말풍선을 감추고,
                        // 그 자리에 아래 스트리밍 미리보기가 보이게 한다.
                        final hiddenTurnId =
                            _retryingTurnId ??
                            (_streamingText.isEmpty ? null : _continuingTurnId);
                        final items = hiddenTurnId == null
                            ? allItems
                            : allItems
                                  .where((i) => i.turn?.id != hiddenTurnId)
                                  .toList();
                        final showPreview =
                            _generating && _streamingText.isNotEmpty;
                        // 첫 토큰(또는 추론 델타)이 오기 전까지 보여주는 '생성 중' 표시.
                        final showTypingIndicator = _generating &&
                            _streamingText.isEmpty &&
                            _reasoningText.isEmpty;
                        // 완결되지 않은 텍스트라도 MessageFormatParser는 안전하게 처리한다
                        // (미완성 태그는 이어지는 내용으로 취급될 뿐 예외를 던지지 않는다).
                        // 최종 저장 결과와 동일한 방식으로 화자별 말풍선을 나눠 보여줘서,
                        // 스트리밍 중 미리보기가 저장 후 렌더링과 어긋나지 않게 한다.
                        final previewSegments = showPreview
                            ? MessageFormatParser.parse(_streamingText)
                            : const <ParsedSpeechSegment>[];
                        final showReasoning =
                            _generating && _reasoningText.isNotEmpty && _selectedPreset?.hideReasoning != true;
                        final introTurnIds = _introTurnIds(allItems);
                        final lastTurnId = _lastTurnId(allItems);
                        if (!_scrolledToLatestOnce && items.isNotEmpty) {
                          _scrolledToLatestOnce = true;
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (_timelineScrollController.hasClients) {
                              _timelineScrollController.jumpTo(
                                _timelineScrollController.position.maxScrollExtent,
                              );
                            }
                          });
                        }
                        final pluginEvent = _pluginSettings.suddenEventEnabled ? pluginState.event : null;
                        return Column(
                          children: [
                            if (_pluginSettings.anyEnabled)
                              PluginStatusBar(
                                settings: _pluginSettings,
                                state: pluginState,
                                onOpenQuests: _openQuestSheet,
                              ),
                            if (pluginEvent != null) SuddenEventGauge(event: pluginEvent, lookup: _lookupMember),
                            Expanded(
                              child: ListView.builder(
                          controller: _timelineScrollController,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          itemCount:
                              items.length +
                              (showReasoning ? 1 : 0) +
                              (showTypingIndicator ? 1 : 0) +
                              previewSegments.length +
                              1,
                          itemBuilder: (context, rawIndex) {
                            if (rawIndex == 0) {
                              return _buildDisclaimerBanner(context);
                            }
                            final index = rawIndex - 1;
                            if (index == items.length && showTypingIndicator) {
                              return const Padding(
                                padding: EdgeInsets.only(bottom: 12),
                                child: _TypingIndicator(),
                              );
                            }
                            if (index == items.length && showReasoning) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _ReasoningBlock(text: _reasoningText),
                              );
                            }
                            final previewStart = items.length +
                                (showReasoning ? 1 : 0) +
                                (showTypingIndicator ? 1 : 0);
                            if (index >= previewStart) {
                              final segment =
                                  previewSegments[index - previewStart];
                              final Widget previewBubble;
                              if (segment.senderType ==
                                  MessageSender.narrator) {
                                previewBubble = _NarratorLine(
                                  text: _resolveJosa(_substituteUser(segment.content)),
                                );
                              } else {
                                final character = _findCharacterByName(
                                  segment.speakerName,
                                );
                                final resolvedName =
                                    character?.name ??
                                    segment.speakerName ??
                                    AppLocalizations.of(
                                      context,
                                    )!.chatDefaultCharacterName;
                                previewBubble = _CharacterMessage(
                                  characterName: resolvedName,
                                  imagePath: character?.imagePath,
                                  message: _resolveJosa(_substituteChar(
                                    _substituteUser(segment.content),
                                    resolvedName,
                                  )),
                                );
                              }
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: previewBubble,
                              );
                            }
                            final item = items[index];
                            final message = item.message;
                            Widget bubble;
                            switch (message.senderType) {
                              case MessageSender.character:
                                final character = _findCharacter(
                                  message.characterId,
                                );
                                final resolvedName =
                                    character?.name ??
                                    message.speakerNameOverride ??
                                    AppLocalizations.of(
                                      context,
                                    )!.chatDefaultCharacterName;
                                bubble = _CharacterMessage(
                                  characterName: resolvedName,
                                  imagePath: character?.imagePath,
                                  message: _resolveJosa(_substituteChar(
                                    _substituteUser(message.content),
                                    resolvedName,
                                  )),
                                );
                                final turn = item.turn;
                                if (turn != null &&
                                    turn.id == lastTurnId &&
                                    !_generating) {
                                  final isIntro = introTurnIds.contains(
                                    turn.id,
                                  );
                                  bubble = GestureDetector(
                                    onHorizontalDragEnd: (details) {
                                      final velocity =
                                          details.primaryVelocity ?? 0;
                                      if (velocity > 200) {
                                        _navigateVersion(
                                          turn,
                                          1,
                                          item.versionCount,
                                          allowGenerateNext: !isIntro,
                                        );
                                      } else if (velocity < -200) {
                                        _navigateVersion(
                                          turn,
                                          -1,
                                          item.versionCount,
                                          allowGenerateNext: true,
                                        );
                                      }
                                    },
                                    child: bubble,
                                  );
                                }
                              case MessageSender.narrator:
                                bubble = _NarratorLine(
                                  text: _resolveJosa(_substituteUser(message.content)),
                                );
                              case MessageSender.user:
                                bubble = _UserMessage(
                                  userName: _profileName,
                                  imagePath: _profileImagePath,
                                  message: message.content,
                                  onLongPress: () =>
                                      _showUserMessageMenu(context, message),
                                );
                              case MessageSender.image:
                                bubble = _IntroImageLine(
                                  imagePath: message.content,
                                );
                              case MessageSender.characterPick:
                                // 스토리챗 플롯에서는 생기지 않는 비주얼 노벨 전용 마커.
                                bubble = const SizedBox.shrink();
                            }
                            // 스냅샷 이미지처럼 턴에 속하지 않는 말풍선이 맨 뒤에 붙을 수 있어서,
                            // '진짜 마지막 항목'이 아니라 '마지막 턴의 마지막 말풍선'인지로 액션 줄을 판단한다.
                            final showActions =
                                !showPreview &&
                                item.turn != null &&
                                item.turn!.id == lastTurnId &&
                                item.isLastBubbleOfTurn &&
                                !_generating;
                            final isIntroTurn =
                                item.turn != null &&
                                introTurnIds.contains(item.turn!.id);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  bubble,
                                  if (showActions) ...[
                                    const SizedBox(height: 6),
                                    _TurnActionRow(
                                      versionCount: item.versionCount,
                                      isIntro: isIntroTurn,
                                      snapshotting: _snapshotting,
                                      onEdit: () => _editTurn(item.turn!),
                                      onRevise: () =>
                                          _openReviseDialog(item.turn!.id),
                                      onRetry: () => _retryTurn(item.turn!.id),
                                      onContinue: () =>
                                          _continueTurn(item.turn!.id),
                                      onPrev: () => _navigateVersion(
                                        item.turn!,
                                        -1,
                                        item.versionCount,
                                        allowGenerateNext: true,
                                      ),
                                      onNext: () => _navigateVersion(
                                        item.turn!,
                                        1,
                                        item.versionCount,
                                        allowGenerateNext: !isIntroTurn,
                                      ),
                                      onSnapshot: _generateSnapshot,
                                    ),
                                  ],
                                  if (item.isLastBubbleOfTurn)
                                    ..._buildTurnPluginWidgets(item, pluginRecords, lastTurnId),
                                ],
                              ),
                            );
                          },
                              ),
                            ),
                          ],
                        );
                      },
                      ),
                    ),
                  ),
                  _buildInputBar(context),
                ],
              ),
            ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios_new,
          color: _textPrimary,
          size: 20,
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        _plotTitle,
        style: TextStyle(
          color: _textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        GestureDetector(
          onTap: () => _showModelPresetSheet(context),
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _pillGrey,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _selectedPreset?.name ??
                      AppLocalizations.of(context)!.chatPresetSelectDefault,
                  style: TextStyle(color: _textPrimary, fontSize: 14),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: _textPrimary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        IconButton(
          icon: Icon(Icons.menu, color: _textPrimary, size: 22),
          onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
        ),
      ],
    );
  }

  Widget _buildChatMenuDrawer(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Drawer(
      backgroundColor: const Color(0xFF1B1B1B),
      width: MediaQuery.of(context).size.width * 0.72,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const SizedBox(height: 8),
                  _DrawerMenuItem(
                    title: l10n.chatDrawerStartFreshTitle,
                    subtitle: l10n.chatDrawerStartFreshSubtitle,
                    onTap: () => _startFresh(context),
                  ),
                  _DrawerMenuItem(
                    title: l10n.chatDrawerResumeTitle,
                    showChevron: true,
                    onTap: () => _openResume(context),
                  ),
                  _DrawerMenuItem(
                    title: l10n.chatDrawerDeleteTitle,
                    onTap: () async {
                      await _sessionRepo.delete(widget.sessionId);
                      if (!context.mounted) return;
                      Navigator.of(context).pop();
                      Navigator.of(context).pop();
                    },
                  ),
                  Divider(color: _bubbleGrey, height: 24),
                  _DrawerMenuItem(
                    title: l10n.chatDrawerProfileTitle,
                    trailingText: _profileName,
                    showChevron: true,
                    onTap: () {
                      Navigator.of(context).pop();
                      _showConversationProfileSheet(context);
                    },
                  ),
                  _DrawerMenuItem(
                    title: l10n.chatDrawerChoicesTitle,
                    trailingText: l10n.chatDrawerChoicesDisabled,
                    showChevron: true,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  _DrawerMenuItem(
                    title: l10n.chatDrawerAuthorNoteTitle,
                    trailingText: _hasAuthorNote ? l10n.chatAuthorNoteOn : null,
                    showChevron: true,
                    onTap: () {
                      Navigator.of(context).pop();
                      _showAuthorNoteSheet();
                    },
                  ),
                  if (_pluginSettings.endingEnabled)
                    _DrawerMenuItem(
                      title: l10n.pluginEndingAutoSuggest,
                      trailingText: _endingAutoSuggest ? l10n.pluginOn : l10n.pluginOff,
                      onTap: () async {
                        final next = !_endingAutoSuggest;
                        await _sessionRepo.setEndingAutoSuggest(widget.sessionId, next);
                        if (mounted) setState(() => _endingAutoSuggest = next);
                      },
                    ),
                  _DrawerMenuItem(
                    title: l10n.chatDrawerMemoryTitle,
                    showChevron: true,
                    onTap: () {
                      Navigator.of(context).pop();
                      _showMemorySheet();
                    },
                  ),
                  Divider(color: _bubbleGrey, height: 24),
                  _DrawerMenuItem(
                    title: l10n.chatDrawerExportTitle,
                    showChevron: true,
                    onTap: () {
                      Navigator.of(context).pop();
                      _showExportSheet();
                    },
                  ),
                  _DrawerMenuItem(
                    title: l10n.chatDrawerImportTitle,
                    subtitle: l10n.chatDrawerImportSubtitle,
                    onTap: () {
                      Navigator.of(context).pop();
                      _importChat();
                    },
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 20,
                ),
                color: _bubbleGrey,
                child: Row(
                  children: [
                    Icon(Icons.logout, color: _textSecondary, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      l10n.chatDrawerExitButton,
                      style: TextStyle(
                        color: _textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSheet(WidgetBuilder builder) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1B1B1B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: builder,
    );
  }

  Future<void> _showAuthorNoteSheet() async {
    final session = await _sessionRepo.getById(widget.sessionId);
    if (session == null || !mounted) return;
    _showSheet(
      (_) => AuthorNoteSheet(
        note: session.authorNote,
        depth: session.authorNoteDepth,
        onSave: (note, depth) async {
          await _sessionRepo.setAuthorNote(widget.sessionId, note: note, depth: depth);
          if (mounted) setState(() => _hasAuthorNote = note.isNotEmpty);
        },
      ),
    );
  }

  /// 드로어 '기억 보기'. 컨텍스트 제한으로 잘려나간 오래된 대화를 요약해둔 내용을 보여주고,
  /// 직접 고치거나 다시 만들 수 있게 한다.
  Future<void> _showMemorySheet() async {
    final memory = await _memoryRepo.getForSession(widget.sessionId);
    if (!mounted) return;
    _showSheet(
      (_) => ChatMemorySheet(
        memory: memory,
        onSave: (text) => _memoryRepo.savePinned(widget.sessionId, text),
        onRegenerate: () async {
          final preset = _selectedPreset;
          final plotId = _plotId;
          if (preset == null || plotId == null) return null;
          return _aiChatService.regenerateMemory(
            sessionId: widget.sessionId,
            plotId: plotId,
            preset: preset,
            userProfileName: _profileName,
            userProfileDescription: _profileDescription,
          );
        },
      ),
    );
  }

  void _showExportSheet() {
    final l10n = AppLocalizations.of(context)!;
    _showSheet(
      (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SheetActionTile(
                icon: Icons.data_object,
                label: l10n.chatExportJsonlOption,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _exportChat('jsonl');
                },
              ),
              const SizedBox(height: 8),
              _SheetActionTile(
                icon: Icons.description_outlined,
                label: l10n.chatExportTextOption,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _exportChat('txt');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _exportChat(String extension) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final content = extension == 'jsonl'
          ? await _chatTransferService.exportJsonl(sessionId: widget.sessionId, userName: _profileName)
          : await _chatTransferService.exportText(sessionId: widget.sessionId, userName: _profileName);
      final safeTitle = _plotTitle.trim().replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final path = await FilePicker.saveFile(
        fileName: '${safeTitle.isEmpty ? 'chat' : safeTitle}.$extension',
        // Android는 jsonl의 MIME 타입을 몰라서 확장자로 거르면 오류가 난다.
        type: FileType.any,
        bytes: utf8.encode(content),
      );
      if (path == null) return; // 취소됨
      messenger.showSnackBar(SnackBar(content: Text(l10n.chatExportSuccessMessage)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.myPageExportFailureMessage(e))));
    }
  }

  Future<void> _importChat() async {
    final l10n = AppLocalizations.of(context)!;
    final plotId = _plotId;
    if (plotId == null || _generating) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _cardBg,
        title: Text(l10n.chatDrawerImportTitle, style: TextStyle(color: _textPrimary)),
        content: Text(l10n.chatImportConfirm, style: TextStyle(color: _textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel, style: TextStyle(color: _mutedText)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonConfirm, style: TextStyle(color: _bubblePurple)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final result = await FilePicker.pickFiles(type: FileType.any);
      if (result == null || result.files.isEmpty) return;
      final newSessionId = await _chatTransferService.importJsonl(
        plotId: plotId,
        currentSessionId: widget.sessionId,
        content: utf8.decode(await result.files.single.readAsBytes()),
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => ChatScreen(sessionId: newSessionId)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.myPageImportFailureMessage(e))),
      );
    }
  }

  Widget _buildDisclaimerBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      color: const Color(0xFF1B1B1B),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: _mutedText, size: 14),
          const SizedBox(width: 6),
          Text(
            AppLocalizations.of(context)!.chatDisclaimerBanner,
            style: TextStyle(color: _mutedText, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Row(
        children: [
          if (_pluginMenuEntries(AppLocalizations.of(context)!).isNotEmpty) ...[
            GestureDetector(
              onTap: () => showPluginMenuSheet(context, _pluginMenuEntries(AppLocalizations.of(context)!)),
              child: Icon(Icons.add_circle_outline, color: _textPrimary, size: 22),
            ),
            const SizedBox(width: 8),
          ],
          GestureDetector(
            onTap: () => _showSuggestionsSheet(context),
            child: Icon(Icons.bolt, color: _textPrimary, size: 22),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: _pillGrey,
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _inputController,
                style: TextStyle(color: _textPrimary, fontSize: 14),
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                minLines: 1,
                maxLines: 6,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: AppLocalizations.of(context)!.chatInputHint,
                  hintStyle: TextStyle(color: _mutedText, fontSize: 14),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _generating ? _cancelGeneration : _sendMessage,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _bubblePurple,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _generating ? Icons.stop_rounded : Icons.arrow_upward,
                color: _textPrimary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showModelPresetSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: _cardBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.75,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: _textGhost,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.chatModelSheetTitle,
                    style: TextStyle(
                      color: _textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.chatModelSheetDescription,
                    style: TextStyle(color: _textFaint, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AiPresetScreen(),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Text(
                          l10n.chatModelSheetPresetSettingsLink,
                          style: TextStyle(
                            color: _textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: _textSecondary,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: SingleChildScrollView(
                      child: StreamBuilder<List<AiPreset>>(
                        stream: _presetRepo.watchAll(),
                        builder: (context, snapshot) {
                          final presets = snapshot.data ?? const [];
                          if (presets.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                l10n.chatModelSheetNoPresets,
                                style: TextStyle(
                                  color: _textFaint,
                                  fontSize: 13,
                                ),
                              ),
                            );
                          }
                          return Column(
                            children: presets.map((preset) {
                              final selected = preset.id == _selectedPreset?.id;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: GestureDetector(
                                  onTap: () async {
                                    await _sessionRepo.setPreset(
                                      widget.sessionId,
                                      preset.id,
                                    );
                                    setState(() => _selectedPreset = preset);
                                    if (sheetContext.mounted)
                                      Navigator.of(sheetContext).pop();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: _bubbleGrey,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: selected
                                            ? _bubblePurple
                                            : Colors.transparent,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                preset.name,
                                                style: TextStyle(
                                                  color: _textPrimary,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                preset.description,
                                                style: TextStyle(
                                                  color: _mutedText,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (selected)
                                          Icon(
                                            Icons.check,
                                            color: _textPrimary,
                                            size: 20,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _startFresh(BuildContext context) async {
    Navigator.of(context).pop();
    final plotId = _plotId;
    if (plotId == null) return;
    final saveCurrent = await StartFreshDialog.show(context);
    if (saveCurrent == null || !context.mounted) return;
    final newSessionId = await _sessionRepo.startFresh(
      plotId: plotId,
      currentSessionId: widget.sessionId,
      saveCurrent: saveCurrent,
    );
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ChatScreen(sessionId: newSessionId)),
    );
  }

  void _showUserMessageMenu(BuildContext context, ChatMessage message) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: _textGhost,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                _SheetActionTile(
                  icon: Icons.restart_alt,
                  label: l10n.chatSheetStartFreshFromHere,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _startFreshFromHere(context, message.id);
                  },
                ),
                const SizedBox(height: 8),
                _SheetActionTile(
                  icon: Icons.copy_outlined,
                  label: l10n.commonCopy,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    Clipboard.setData(ClipboardData(text: message.content));
                  },
                ),
                const SizedBox(height: 8),
                _SheetActionTile(
                  icon: Icons.delete_outline,
                  label: l10n.commonDelete,
                  isDestructive: true,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _turnRepo.deleteFromMessage(widget.sessionId, message.id);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _startFreshFromHere(BuildContext context, int messageId) async {
    final plotId = _plotId;
    if (plotId == null) return;
    final confirmed = await StartFreshFromHereDialog.show(context);
    if (confirmed != true || !context.mounted) return;
    final newSessionId = await _sessionRepo.startFreshFromMessage(
      plotId: plotId,
      currentSessionId: widget.sessionId,
      uptoMessageId: messageId,
    );
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ChatScreen(sessionId: newSessionId)),
    );
  }

  Future<void> _openResume(BuildContext context) async {
    Navigator.of(context).pop();
    final plotId = _plotId;
    if (plotId == null) return;
    final resumedId = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => ResumeConversationsScreen(
          plotId: plotId,
          currentSessionId: widget.sessionId,
        ),
      ),
    );
    if (resumedId == null || !context.mounted) return;
    Navigator.of(context).pop();
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ChatScreen(sessionId: resumedId)));
  }

  void _showConversationProfileSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: _textGhost,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.chatProfileSheetTitle,
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ConversationProfileEditScreen(
                          profileId: null,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: _bubbleGrey,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.add, color: _textSecondary, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          l10n.chatProfileSheetAddButton,
                          style: TextStyle(
                            color: _textPrimary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Flexible(
                  child: StreamBuilder<List<ConversationProfile>>(
                    stream: _profileRepo.watchAll(scope: PlotType.storyChat),
                    builder: (context, snapshot) {
                      final profiles = snapshot.data ?? const [];
                      return ListView.separated(
                        shrinkWrap: true,
                        itemCount: profiles.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final profile = profiles[index];
                          final selected = profile.id == _profileId;
                          return InkWell(
                            onTap: () async {
                              await _sessionRepo.setConversationProfile(
                                widget.sessionId,
                                profile.id,
                              );
                              setState(() {
                                _profileId = profile.id;
                                _profileName = profile.name;
                                _profileImagePath = profile.imagePath;
                                _profileDescription = profile.description;
                              });
                              if (sheetContext.mounted)
                                Navigator.of(sheetContext).pop();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                              child: Row(
                                children: [
                                  Stack(
                                    children: [
                                      LocalAvatar(
                                        imagePath: profile.imagePath,
                                        radius: 20,
                                      ),
                                      if (selected)
                                        Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: Container(
                                            width: 16,
                                            height: 16,
                                            decoration: BoxDecoration(
                                              color: _bubblePurple,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.check,
                                              color: _textPrimary,
                                              size: 11,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      profile.name,
                                      style: TextStyle(
                                        color: _textPrimary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.edit_outlined,
                                      color: _mutedText,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      Navigator.of(sheetContext).pop();
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              ConversationProfileEditScreen(
                                                profileId: profile.id,
                                              ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DrawerMenuItem extends StatelessWidget {
  const _DrawerMenuItem({
    required this.title,
    this.subtitle,
    this.trailingText,
    this.showChevron = false,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? trailingText;
  final bool showChevron;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: PaletteScope.of(context).textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: PaletteScope.of(context).textFaint,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: TextStyle(color: PaletteScope.of(context).textSecondary, fontSize: 13),
              ),
              const SizedBox(width: 4),
            ],
            if (showChevron)
              Icon(Icons.chevron_right, color: PaletteScope.of(context).textFaint, size: 18),
          ],
        ),
      ),
    );
  }
}

/// 유저 말풍선을 길게 누르면(데스크톱은 우클릭) 뜨는 바텀시트의 항목 한 줄.
class _SheetActionTile extends StatelessWidget {
  const _SheetActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? PaletteScope.of(context).danger : PaletteScope.of(context).textPrimary;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: PaletteScope.of(context).surfaceAlt,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: TextStyle(color: color, fontSize: 14))),
          ],
        ),
      ),
    );
  }
}

class _CharacterMessage extends StatelessWidget {
  const _CharacterMessage({
    required this.characterName,
    required this.message,
    this.imagePath,
  });

  final String characterName;
  final String message;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LocalAvatar(imagePath: imagePath, radius: 16, icon: Icons.pets),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                characterName,
                style: TextStyle(color: PaletteScope.of(context).textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: PaletteScope.of(context).surfaceAlt,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: FormattedMessageText(
                  message,
                  style: TextStyle(color: PaletteScope.of(context).textPrimary, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 인트로 탭에서 첨부한 이미지 한 장, 또는 스냅샷으로 생성된 이미지. 마이페이지 >
/// 환경설정에서 고른 표시 방식(정사각형/가로 꽉 채우기)을 따른다.
class _IntroImageLine extends StatelessWidget {
  const _IntroImageLine({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 40),
      child: ValueListenableBuilder<ChatImageDisplayMode>(
        valueListenable: chatImagePreferences,
        builder: (context, mode, _) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: mode == ChatImageDisplayMode.fullWidth
                ? Image.file(
                    File(imagePath),
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Image.file(
                    File(imagePath),
                    width: 160,
                    height: 160,
                    fit: BoxFit.cover,
                  ),
          );
        },
      ),
    );
  }
}

/// 요청을 보낸 뒤 첫 토큰(또는 추론 델타)이 도착하기 전까지 보여주는 '생성 중' 표시.
class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(strokeWidth: 2, color: PaletteScope.of(context).textMuted),
        ),
        const SizedBox(width: 8),
        Text(
          AppLocalizations.of(context)!.chatGeneratingIndicator,
          style: TextStyle(color: PaletteScope.of(context).textMuted, fontSize: 13),
        ),
      ],
    );
  }
}

class _NarratorLine extends StatelessWidget {
  const _NarratorLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.reorder, color: PaletteScope.of(context).textMuted, size: 16),
        const SizedBox(width: 6),
        Expanded(
          child: FormattedMessageText(
            text,
            style: TextStyle(color: PaletteScope.of(context).textMuted, fontSize: 14),
          ),
        ),
      ],
    );
  }
}

/// 추론(reasoning/thinking) 모델이 답변 전 생각하는 과정을 실시간으로 보여주는 블록.
/// 저장되지 않는 휘발성 표시로, 생성이 끝나면(또는 답변이 나오기 시작하면) 사라진다.
class _ReasoningBlock extends StatelessWidget {
  const _ReasoningBlock({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(left: 40),
      decoration: BoxDecoration(
        color: PaletteScope.of(context).surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: PaletteScope.of(context).border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: PaletteScope.of(context).textFaint,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.chatReasoningInProgressLabel,
                style: TextStyle(
                  color: PaletteScope.of(context).textFaint,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            text,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: PaletteScope.of(context).textFaint,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _UserMessage extends StatelessWidget {
  const _UserMessage({
    required this.userName,
    required this.message,
    this.imagePath,
    this.onLongPress,
  });

  final String userName;
  final String message;
  final String? imagePath;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                userName,
                style: TextStyle(color: PaletteScope.of(context).textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onLongPress: onLongPress,
                onSecondaryTap: onLongPress,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: PaletteScope.of(context).primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: FormattedMessageText(
                    message,
                    style: TextStyle(color: PaletteScope.of(context).textPrimary, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        LocalAvatar(imagePath: imagePath, radius: 16),
      ],
    );
  }
}

/// 세션 전체에서 가장 마지막 AI 턴 아래에만 그리는 액션 버튼 줄.
/// 인트로 턴에서는 AI 수정/재시도/스냅샷을 숨기고 수정(+ 인트로 버전이 여럿이면 이전/다음)만 남긴다.
/// 일반 턴은 버전이 하나뿐이면 [수정/AI 수정/이어쓰기/스냅샷/재시도], 재시도로 버전이 여러 개가 되면
/// [수정/AI 수정/이어쓰기/스냅샷/이전<, 다음>]으로 바뀐다. '>'를 마지막 버전에서 누르면 새로 하나 더 생성한다.
class _TurnActionRow extends StatelessWidget {
  const _TurnActionRow({
    required this.versionCount,
    required this.isIntro,
    required this.snapshotting,
    required this.onEdit,
    required this.onRevise,
    required this.onRetry,
    required this.onContinue,
    required this.onPrev,
    required this.onNext,
    required this.onSnapshot,
  });

  final int versionCount;
  final bool isIntro;
  final bool snapshotting;
  final VoidCallback onEdit;
  final VoidCallback onRevise;
  final VoidCallback onRetry;
  final VoidCallback onContinue;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onSnapshot;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _RoundIconButton(icon: Icons.edit_outlined, onTap: onEdit),
          if (!isIntro) ...[
            const SizedBox(width: 8),
            _RoundIconButton(icon: Icons.auto_fix_high, onTap: onRevise),
            const SizedBox(width: 8),
            Tooltip(
              message: AppLocalizations.of(context)!.chatContinueTooltip,
              child: _RoundIconButton(icon: Icons.playlist_add, onTap: onContinue),
            ),
            const SizedBox(width: 8),
            if (snapshotting)
              SizedBox(
                width: 32,
                height: 32,
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: PaletteScope.of(context).textSecondary,
                  ),
                ),
              )
            else
              _RoundIconButton(
                icon: Icons.camera_alt_outlined,
                onTap: onSnapshot,
              ),
          ],
          if (versionCount <= 1) ...[
            if (!isIntro) ...[
              const SizedBox(width: 8),
              _RoundIconButton(icon: Icons.refresh, onTap: onRetry),
            ],
          ] else ...[
            const SizedBox(width: 8),
            _RoundIconButton(icon: Icons.chevron_left, onTap: onPrev),
            const SizedBox(width: 8),
            _RoundIconButton(icon: Icons.chevron_right, onTap: onNext),
          ],
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: PaletteScope.of(context).surfaceAlt,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: PaletteScope.of(context).textSecondary, size: 16),
      ),
    );
  }
}

/// 번개 버튼을 누르면 뜨는 바텀시트. 열리자마자 AI에게 다음 대화 후보 3개를 요청하고,
/// 각 후보를 탭하면 입력창에 채워주고 화살표를 누르면 바로 전송한다.
class _SuggestionsSheet extends StatefulWidget {
  const _SuggestionsSheet({
    required this.onGenerate,
    required this.onUseSuggestion,
    required this.onSendSuggestion,
  });

  final Future<List<String>> Function() onGenerate;
  final void Function(String text) onUseSuggestion;
  final void Function(String text) onSendSuggestion;

  @override
  State<_SuggestionsSheet> createState() => _SuggestionsSheetState();
}

class _SuggestionsSheetState extends State<_SuggestionsSheet> {
  ColorPalette get _p => PaletteScope.of(context);
  Color get _textGhost => _p.textGhost;
  Color get _textPrimary => _p.textPrimary;
  Color get _textFaint => _p.textFaint;
  Color get _danger => _p.danger;
  Color get _pillGrey => _p.surfaceAlt;
  late final Future<List<String>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.onGenerate();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: _textGhost,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.bolt,
                  color: PaletteScope.of(context).primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.chatSuggestSheetTitle,
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.chatSuggestUseHint,
              style: TextStyle(color: _textFaint, fontSize: 12),
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<String>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: PaletteScope.of(context).primary,
                      ),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      l10n.chatSuggestFailureMessage(snapshot.error!),
                      style: TextStyle(
                        color: _danger,
                        fontSize: 13,
                      ),
                    ),
                  );
                }
                final suggestions = snapshot.data ?? const [];
                if (suggestions.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      l10n.chatSuggestEmptyMessage,
                      style: TextStyle(
                        color: _textFaint,
                        fontSize: 13,
                      ),
                    ),
                  );
                }
                return Column(
                  children: suggestions
                      .map(
                        (suggestion) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => widget.onUseSuggestion(suggestion),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _pillGrey,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      suggestion,
                                      style: TextStyle(
                                        color: _textPrimary,
                                        fontSize: 14,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(15),
                                    onTap: () =>
                                        widget.onSendSuggestion(suggestion),
                                    child: SizedBox(
                                      width: 30,
                                      height: 30,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: PaletteScope.of(context).primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.arrow_forward,
                                          color: _textPrimary,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
