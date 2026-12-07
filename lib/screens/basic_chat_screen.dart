import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../data/ai/basic_chat_service.dart';
import '../data/db/database.dart';
import '../data/local_image_store.dart';
import '../data/repositories/ai_preset_repository.dart';
import '../data/repositories/basic_instruction_preset_repository.dart';
import '../data/repositories/basic_message_repository.dart';
import '../data/repositories/basic_session_repository.dart';
import '../l10n/app_localizations.dart';
import '../widgets/basic_markdown_text.dart';
import 'ai_preset_screen.dart';
import '../data/theme/palette_scope.dart';

/// 기본(범용 AI 대화) 화면. 플롯/캐릭터 없이 모델과 직접 대화한다.
/// 별도 시스템 프롬프트는 없고, 세션별 Instructions를 시스템 메시지로 쓴다.
/// 이미지·문서 첨부와 Instructions 설정/프리셋 저장을 지원하고,
/// AI 답변은 마크다운(코드 상자 포함)으로 렌더링한다.
class BasicChatScreen extends StatefulWidget {
  const BasicChatScreen({super.key, required this.sessionId});

  final int sessionId;

  @override
  State<BasicChatScreen> createState() => _BasicChatScreenState();
}

class _BasicChatScreenState extends State<BasicChatScreen> {
  Color get _bubbleGrey => PaletteScope.of(context).surfaceAlt;
  Color get _bubblePurple => PaletteScope.of(context).primary;
  Color get _pillGrey => PaletteScope.of(context).surfaceAlt;
  Color get _mutedText => PaletteScope.of(context).textMuted;
  Color get _cardBg => PaletteScope.of(context).surface;
  Color get _textPrimary => PaletteScope.of(context).textPrimary;
  Color get _textFaint => PaletteScope.of(context).textFaint;
  Color get _textSecondary => PaletteScope.of(context).textSecondary;
  Color get _textGhost => PaletteScope.of(context).textGhost;

  final _scaffoldKey = GlobalKey<ScaffoldState>();

  late final BasicSessionRepository _sessionRepo;
  late final BasicMessageRepository _messageRepo;
  late final BasicInstructionPresetRepository _instructionPresetRepo;
  late final AiPresetRepository _presetRepo;
  final _basicChatService = BasicChatService();
  final _imageStore = LocalImageStore();
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _pendingAttachments = <_PendingAttachment>[];

  bool _loading = true;
  String _title = '';
  String _instructions = '';
  AiPreset? _selectedPreset;
  bool _generating = false;
  String _streamingText = '';
  _BasicCancelToken? _cancelToken;

  /// 전송 전에 입력창 위에 미리보기 칩으로 보여주는 대기 중 첨부들. 골라두기만 하고
  /// 전송 버튼을 눌러야 실제로 메시지로 나간다.

  @override
  void initState() {
    super.initState();
    final db = AppDatabase.instance;
    _sessionRepo = BasicSessionRepository(db);
    _messageRepo = BasicMessageRepository(db);
    _instructionPresetRepo = BasicInstructionPresetRepository(db);
    _presetRepo = AiPresetRepository(db);
    _load();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final session = await _sessionRepo.getById(widget.sessionId);
    if (session == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    AiPreset? preset;
    if (session.presetId != null) {
      preset = await _presetRepo.getById(session.presetId!);
    } else {
      final defaultPreset = await _presetRepo.getDefault();
      if (defaultPreset != null) {
        preset = defaultPreset;
        await _sessionRepo.setPreset(widget.sessionId, defaultPreset.id);
      }
    }
    if (!mounted) return;
    setState(() {
      _title = session.title;
      _instructions = session.instructions;
      _selectedPreset = preset;
      _loading = false;
    });
  }

  Future<void> _pickPreset() async {
    final l10n = AppLocalizations.of(context)!;
    final presets = await _presetRepo.watchAll().first;
    if (!mounted) return;
    if (presets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.plotAiGeneratePresetEmptyHint)),
      );
      return;
    }
    final selected = await showModalBottomSheet<AiPreset>(
      context: context,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.talkPresetSheetTitle,
                        style: TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AiPresetScreen()),
                        );
                      },
                      child: Text(l10n.chatModelSheetPresetSettingsLink),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    ...presets.map((preset) => ListTile(
                          title: Text(preset.name, style: TextStyle(color: _textPrimary)),
                          subtitle: Text(
                            preset.modelName,
                            style: TextStyle(color: _textFaint, fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: _selectedPreset?.id == preset.id ? Icon(Icons.check, color: _bubblePurple) : null,
                          onTap: () => Navigator.of(sheetContext).pop(preset),
                        )),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
    if (selected == null) return;
    await _sessionRepo.setPreset(widget.sessionId, selected.id);
    if (mounted) setState(() => _selectedPreset = selected);
  }

  /// Instructions 편집 시트. 현재 지침을 고치고 저장하거나, 프리셋으로 저장/
  /// 불러올 수 있다.
  Future<void> _openInstructionsSheet() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: _instructions);
    final presetNameController = TextEditingController();
    var saved = false;
    await showModalBottomSheet(
      context: context,
      backgroundColor: _cardBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            Future<void> saveInstructions() async {
              await _sessionRepo.setInstructions(widget.sessionId, controller.text.trim());
              setState(() => _instructions = controller.text.trim());
              saved = true;
              if (sheetContext.mounted) Navigator.of(sheetContext).pop();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.basicInstructionsSavedMessage)),
                );
              }
            }

            Future<void> saveAsPreset() async {
              final name = presetNameController.text.trim();
              if (name.isEmpty || controller.text.trim().isEmpty) return;
              await _instructionPresetRepo.save(name: name, content: controller.text.trim());
              presetNameController.clear();
              setSheetState(() {});
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  20 + MediaQuery.of(sheetContext).viewInsets.bottom,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(color: _textGhost, borderRadius: BorderRadius.circular(2)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.basicInstructionsTitle,
                        style: TextStyle(color: _textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: controller,
                        maxLines: 5,
                        minLines: 3,
                        style: TextStyle(color: _textPrimary, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: l10n.basicInstructionsHint,
                          hintStyle: TextStyle(color: _textFaint, fontSize: 13),
                          filled: true,
                          fillColor: _pillGrey,
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: saveInstructions,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _bubblePurple,
                            foregroundColor: _textPrimary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(l10n.commonSave),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.basicInstructionPresetTitle,
                        style: TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: presetNameController,
                              style: TextStyle(color: _textPrimary, fontSize: 13),
                              decoration: InputDecoration(
                                hintText: l10n.basicInstructionPresetNameHint,
                                hintStyle: TextStyle(color: _textFaint, fontSize: 12),
                                filled: true,
                                fillColor: _pillGrey,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: saveAsPreset,
                            child: Text(l10n.basicInstructionPresetSaveButton, style: const TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      StreamBuilder<List<BasicInstructionPreset>>(
                        stream: _instructionPresetRepo.watchAll(),
                        builder: (context, snapshot) {
                          final presets = snapshot.data ?? const [];
                          if (presets.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(l10n.basicInstructionPresetEmpty,
                                  style: TextStyle(color: _textFaint, fontSize: 12.5)),
                            );
                          }
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: presets
                                .map((preset) => ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text(preset.name,
                                          style: TextStyle(color: _textPrimary, fontSize: 14)),
                                      subtitle: Text(
                                        preset.content,
                                        style: TextStyle(color: _textFaint, fontSize: 12),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      trailing: IconButton(
                                        icon: Icon(Icons.delete_outline, color: _mutedText, size: 18),
                                        onPressed: () => _instructionPresetRepo.delete(preset.id),
                                      ),
                                      onTap: () {
                                        controller.text = preset.content;
                                        setSheetState(() {});
                                      },
                                    ))
                                .toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    controller.dispose();
    presetNameController.dispose();
    if (saved) return;
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    final pending = List<_PendingAttachment>.of(_pendingAttachments);
    if ((text.isEmpty && pending.isEmpty) || _generating) return;
    _inputController.clear();
    setState(() => _pendingAttachments.clear());
    // 제목 자동 지정을 위해 전송 전 비어 있었는지 기억해둔다.
    final wasEmpty = (await _messageRepo.getBySession(widget.sessionId)).isEmpty;
    if (pending.isEmpty) {
      await _messageRepo.send(
        sessionId: widget.sessionId,
        sender: BasicMessageSender.user,
        content: text,
      );
    } else {
      // 첨부가 여러 개면 첫 메시지에 입력 텍스트를 싣고 나머지는 첨부만 보낸다.
      for (var i = 0; i < pending.length; i++) {
        await _messageRepo.send(
          sessionId: widget.sessionId,
          sender: BasicMessageSender.user,
          content: i == 0 ? text : '',
          attachmentPath: pending[i].path,
          attachmentType: pending[i].type,
          attachmentText: pending[i].text,
        );
      }
    }
    // 첫 메시지면 세션 제목을 자동 지정한다.
    if (wasEmpty && _title == '새 대화') {
      final previewSource = text.isNotEmpty
          ? text
          : (pending.isNotEmpty ? pending.first.path.split(Platform.pathSeparator).last : '새 대화');
      final newTitle = previewSource.length > 20 ? previewSource.substring(0, 20) : previewSource;
      await _sessionRepo.setTitle(widget.sessionId, newTitle);
      if (mounted) setState(() => _title = newTitle);
    }
    await _generateReply();
  }

  Future<void> _generateReply() async {
    final l10n = AppLocalizations.of(context)!;
    final preset = _selectedPreset;
    if (preset == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.basicNoPresetMessage)));
      return;
    }
    final cancelToken = _BasicCancelToken();
    setState(() {
      _generating = true;
      _streamingText = '';
      _cancelToken = cancelToken;
    });
    try {
      final history = await _messageRepo.getBySession(widget.sessionId);
      final session = await _sessionRepo.getById(widget.sessionId);
      final buffer = StringBuffer();
      await for (final delta in _basicChatService.streamReply(
        preset: preset,
        instructions: session?.instructions ?? '',
        history: history,
      )) {
        buffer.write(delta);
        if (mounted) setState(() => _streamingText = buffer.toString());
        if (cancelToken.isCancelled) break;
      }
      final fullText = buffer.toString().trim();
      if (fullText.isNotEmpty) {
        await _messageRepo.send(
          sessionId: widget.sessionId,
          sender: BasicMessageSender.assistant,
          content: fullText,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.chatGenerateFailureMessage(e))),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _generating = false;
          _streamingText = '';
          _cancelToken = null;
        });
      }
    }
  }

  void _cancelGeneration() => _cancelToken?.cancel();

  /// 문서 첨부에서 AI에게 보낼 텍스트를 뽑는다. 2MB 이하 텍스트 파일만 읽고,
  /// 20000자까지만 전달한다. 읽을 수 없으면 null(파일명만 표시).
  Future<String?> _extractDocumentText(String path) async {
    try {
      final file = File(path);
      if (await file.length() > 2 * 1024 * 1024) return null;
      final bytes = await file.readAsBytes();
      final text = utf8.decode(bytes, allowMalformed: true).trim();
      if (text.isEmpty) return null;
      // 바이너리 파일이면 디코드 결과가 깨지므로 포기한다.
      final replacementCount = '�'.allMatches(text).length;
      if (replacementCount > text.length * 0.1) return null;
      return text.length > 20000 ? text.substring(0, 20000) : text;
    } catch (_) {
      return null;
    }
  }

  Future<void> _showAttachmentSheet() async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.talkAttachmentSheetTitle,
                    style: TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.image_outlined, color: _textPrimary),
                title: Text(l10n.talkAttachmentImageOption, style: TextStyle(color: _textPrimary)),
                onTap: () => Navigator.of(sheetContext).pop('image'),
              ),
              ListTile(
                leading: Icon(Icons.description_outlined, color: _textPrimary),
                title: Text(l10n.talkAttachmentDocumentOption, style: TextStyle(color: _textPrimary)),
                onTap: () => Navigator.of(sheetContext).pop('document'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (choice == null) return;

    final type = choice == 'image' ? TalkAttachmentType.image : TalkAttachmentType.document;
    final result = await FilePicker.pickFiles();
    if (result == null || result.files.isEmpty) return;
    final picked = result.files.single;
    final bytes = await picked.readAsBytes();
    final ext = picked.extension == null || picked.extension!.isEmpty ? '' : '.${picked.extension}';
    final savedPath = await _imageStore.saveBytes('basic_attachment', bytes, ext: ext.isEmpty ? '.bin' : ext);

    if (!mounted) return;
    if (type == TalkAttachmentType.image && _selectedPreset?.supportsVision != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.talkVisionUnsupportedNote)),
      );
    }
    // 바로 전송하지 않고 입력창 위 미리보기 칩에 올려둔다. 전송 버튼을 눌러야 나간다.
    final docText = type == TalkAttachmentType.document ? await _extractDocumentText(savedPath) : null;
    if (!mounted) return;
    setState(() {
      _pendingAttachments.add(_PendingAttachment(path: savedPath, type: type, text: docText));
    });
  }

  /// 첨부 이미지를 전체 화면으로 확대해서 보여준다. 핀치 줌 지원.
  void _openImageViewer(String path) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => _BasicImageViewer(path: path)),
    );
  }

  Future<void> _startFresh() async {
    Navigator.of(context).pop();
    final current = await _sessionRepo.getById(widget.sessionId);
    final newSessionId = await _sessionRepo.createSession(presetId: current?.presetId);
    if (current != null && current.instructions.isNotEmpty) {
      await _sessionRepo.setInstructions(newSessionId, current.instructions);
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => BasicChatScreen(sessionId: newSessionId)),
    );
  }

  void _showUserMessageMenu(BasicMessage message) {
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
                  decoration: BoxDecoration(color: _textGhost, borderRadius: BorderRadius.circular(2)),
                ),
                _BasicSheetActionTile(
                  icon: Icons.copy_outlined,
                  label: l10n.commonCopy,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    Clipboard.setData(ClipboardData(text: message.content));
                  },
                ),
                const SizedBox(height: 8),
                _BasicSheetActionTile(
                  icon: Icons.delete_outline,
                  label: l10n.commonDelete,
                  isDestructive: true,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _messageRepo.deleteFrom(widget.sessionId, message.id);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _editMessage(BasicMessage message) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: message.content);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: _cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.talkEditMessageTitle,
                      style: TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: _mutedText, size: 20),
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                  IconButton(
                    icon: Icon(Icons.check, color: _bubblePurple, size: 20),
                    onPressed: () => Navigator.of(dialogContext).pop(controller.text),
                  ),
                ],
              ),
              TextField(
                controller: controller,
                autofocus: true,
                maxLines: 8,
                minLines: 3,
                style: TextStyle(color: _textPrimary, fontSize: 14),
                decoration: const InputDecoration(border: InputBorder.none),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == null) return;
    await _messageRepo.updateContent(message.id, result.trim());
  }

  Future<void> _retryLastMessage(BasicMessage message) async {
    await _messageRepo.delete(message.id);
    await _generateReply();
  }

  /// 마지막 AI 답변 전체를 클립보드에 복사한다.
  void _copyMessage(BasicMessage message) {
    Clipboard.setData(ClipboardData(text: message.content));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.basicCopiedMessage)),
    );
  }

  bool _sameDate(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  bool _sameMinute(DateTime a, DateTime b) =>
      _sameDate(a, b) && a.hour == b.hour && a.minute == b.minute;

  String _formatDateDivider(DateTime dt) => DateFormat('yyyy년 M월 d일 EEEE', 'ko').format(dt);

  String _formatTime(DateTime dt) => DateFormat('a h:mm', 'ko').format(dt);

  List<_BasicRenderEntry> _buildRenderEntries(List<BasicMessage> messages) {
    final entries = <_BasicRenderEntry>[];
    for (var i = 0; i < messages.length; i++) {
      final message = messages[i];
      final prev = i > 0 ? messages[i - 1] : null;
      if (prev == null || !_sameDate(prev.createdAt, message.createdAt)) {
        entries.add(_BasicRenderEntry.divider(message.createdAt));
      }
      final next = i + 1 < messages.length ? messages[i + 1] : null;
      final showTime = next == null || next.sender != message.sender || !_sameMinute(next.createdAt, message.createdAt);
      entries.add(_BasicRenderEntry.message(message, showTime));
    }
    return entries;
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
            const SizedBox(height: 8),
            _BasicDrawerMenuItem(
              title: l10n.basicNewChatButton,
              subtitle: l10n.basicInstructionsTitle,
              onTap: _startFresh,
            ),
            _BasicDrawerMenuItem(
              title: l10n.basicInstructionsTitle,
              trailingText: _instructions.isEmpty ? null : '✓',
              showChevron: true,
              onTap: () {
                Navigator.of(context).pop();
                _openInstructionsSheet();
              },
            ),
            _BasicDrawerMenuItem(
              title: l10n.basicDeleteConfirmTitle,
              onTap: () async {
                await _sessionRepo.delete(widget.sessionId);
                if (!context.mounted) return;
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
            ),
            Divider(color: _bubbleGrey, height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(
                _selectedPreset == null
                    ? l10n.basicNoPresetMessage
                    : '${_selectedPreset!.name} · ${_selectedPreset!.modelName}',
                style: TextStyle(color: _textFaint, fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Spacer(),
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                color: _bubbleGrey,
                child: Row(
                  children: [
                    Icon(Icons.logout, color: _textSecondary, size: 18),
                    const SizedBox(width: 8),
                    Text(l10n.talkDrawerExitButton, style: TextStyle(color: _textSecondary, fontSize: 14)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      endDrawer: _buildChatMenuDrawer(context),
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: _textPrimary, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: GestureDetector(
          onTap: _pickPreset,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.smart_toy_outlined, color: _textPrimary, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _title.isEmpty ? l10n.basicChatTitle : _title,
                      style: TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _selectedPreset?.name ?? l10n.basicNoPresetMessage,
                      style: TextStyle(color: _textFaint, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.tune, color: _instructions.isNotEmpty ? _bubblePurple : _textPrimary, size: 22),
            tooltip: l10n.basicInstructionsTitle,
            onPressed: _openInstructionsSheet,
          ),
          IconButton(
            icon: Icon(Icons.menu, color: _textPrimary, size: 22),
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: _bubblePurple))
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: StreamBuilder<List<BasicMessage>>(
                      stream: _messageRepo.watchBySession(widget.sessionId),
                      builder: (context, snapshot) {
                        final messages = snapshot.data ?? const [];
                        if (messages.isEmpty && !_generating) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                l10n.basicChatEmptyHint,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: _textFaint, fontSize: 13.5, height: 1.5),
                              ),
                            ),
                          );
                        }
                        final entries = _buildRenderEntries(messages).reversed.toList();
                        final showTyping = _generating && _streamingText.isEmpty;
                        final showPreview = _generating && _streamingText.isNotEmpty;
                        final lastMessageId = messages.isEmpty ? null : messages.last.id;
                        return ListView.builder(
                          controller: _scrollController,
                          reverse: true,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          itemCount: entries.length + (showTyping || showPreview ? 1 : 0),
                          itemBuilder: (context, reversedIndex) {
                            if (reversedIndex == 0 && (showTyping || showPreview)) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: showPreview
                                      ? _BasicBubble(
                                          text: _streamingText,
                                          isUser: false,
                                          bubbleColor: _bubbleGrey,
                                        )
                                      : const _BasicTypingIndicator(),
                                ),
                              );
                            }
                            final entryIndex = reversedIndex - (showTyping || showPreview ? 1 : 0);
                            final entry = entries[entryIndex];
                            if (entry.isDivider) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: _BasicDateDividerPill(text: _formatDateDivider(entry.dividerDate!)),
                              );
                            }
                            final message = entry.message!;
                            final isUser = message.sender == BasicMessageSender.user;
                            final timeText = entry.showTime ? _formatTime(message.createdAt) : null;
                            final isLastAssistantMessage =
                                !isUser && message.id == lastMessageId && !_generating;

                            Widget row;
                            if (isUser) {
                              row = GestureDetector(
                                onLongPress: () => _showUserMessageMenu(message),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (timeText != null) ...[
                                      Text(timeText, style: TextStyle(color: _mutedText, fontSize: 11)),
                                      const SizedBox(width: 6),
                                    ],
                                    _BasicBubble(
                                      text: message.content,
                                      isUser: true,
                                      bubbleColor: _bubblePurple,
                                      attachmentPath: message.attachmentPath,
                                      attachmentType: message.attachmentType,
                                      onTapImage: message.attachmentPath == null
                                          ? null
                                          : () => _openImageViewer(message.attachmentPath!),
                                    ),
                                  ],
                                ),
                              );
                            } else {
                              row = Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Icon(Icons.smart_toy_outlined, color: _mutedText, size: 20),
                                  const SizedBox(width: 8),
                                  _BasicBubble(
                                    text: message.content,
                                    isUser: false,
                                    bubbleColor: _bubbleGrey,
                                    attachmentPath: message.attachmentPath,
                                    attachmentType: message.attachmentType,
                                    onTapImage: message.attachmentPath == null
                                        ? null
                                        : () => _openImageViewer(message.attachmentPath!),
                                  ),
                                  if (timeText != null) ...[
                                    const SizedBox(width: 6),
                                    Text(timeText, style: TextStyle(color: _mutedText, fontSize: 11)),
                                  ],
                                ],
                              );
                            }

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment:
                                    isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                children: [
                                  Align(
                                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                                    child: row,
                                  ),
                                  if (isLastAssistantMessage) ...[
                                    const SizedBox(height: 6),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 28),
                                      child: Row(
                                        children: [
                                          _BasicRoundIconButton(
                                              icon: Icons.copy_outlined, onTap: () => _copyMessage(message)),
                                          const SizedBox(width: 8),
                                          _BasicRoundIconButton(
                                              icon: Icons.edit_outlined, onTap: () => _editMessage(message)),
                                          const SizedBox(width: 8),
                                          _BasicRoundIconButton(
                                              icon: Icons.refresh, onTap: () => _retryLastMessage(message)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  _buildInputBar(),
                ],
              ),
            ),
    );
  }

  Widget _buildInputBar() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_pendingAttachments.isNotEmpty) ...[
            SizedBox(
              height: 80,
              child: ReorderableListView(
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                proxyDecorator: (child, _, _) => child,
                onReorderItem: (oldIndex, newIndex) {
                  setState(() {
                    final item = _pendingAttachments.removeAt(oldIndex);
                    _pendingAttachments.insert(newIndex, item);
                  });
                },
                children: [
                  for (final attachment in _pendingAttachments)
                    Padding(
                      key: ValueKey(attachment),
                      padding: const EdgeInsets.only(right: 8),
                      child: _PendingAttachmentChip(
                        attachment: attachment,
                        onRemove: () => setState(() => _pendingAttachments.remove(attachment)),
                        onTapImage: () => _openImageViewer(attachment.path),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              GestureDetector(
                onTap: _generating ? null : _showAttachmentSheet,
                child: Icon(Icons.add_circle_outline, color: _generating ? _textGhost : _textPrimary, size: 22),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(color: _pillGrey, borderRadius: BorderRadius.circular(24)),
                  child: TextField(
                    controller: _inputController,
                    style: TextStyle(color: _textPrimary, fontSize: 14),
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    minLines: 1,
                    maxLines: 6,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: l10n.chatInputHint,
                      hintStyle: TextStyle(color: _mutedText, fontSize: 14),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _generating ? _cancelGeneration : () => _sendMessage(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: _bubblePurple, shape: BoxShape.circle),
                  child: Icon(_generating ? Icons.stop_rounded : Icons.arrow_upward, color: _textPrimary, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 전송 대기 중인 첨부 하나. 파일은 저장된 경로만 들고 있고, 문서는 미리 뽑아둔
/// 텍스트를 함께 들고 있다.
class _PendingAttachment {
  const _PendingAttachment({required this.path, required this.type, this.text});

  final String path;
  final TalkAttachmentType type;
  final String? text;
}

/// 입력창 위에 뜨는 첨부 미리보기 칩. 이미지면 썸네일(누르면 확대, 길게 눌러
/// 끌면 순서 변경), 문서면 파일명 + X 버튼.
class _PendingAttachmentChip extends StatelessWidget {
  const _PendingAttachmentChip({required this.attachment, required this.onRemove, required this.onTapImage});

  final _PendingAttachment attachment;
  final VoidCallback onRemove;
  final VoidCallback onTapImage;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (attachment.type == TalkAttachmentType.image)
          GestureDetector(
            onTap: onTapImage,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(File(attachment.path), width: 72, height: 72, fit: BoxFit.cover),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: palette.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.description_outlined, color: palette.textSecondary, size: 18),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Text(
                    attachment.path.split(Platform.pathSeparator).last,
                    style: TextStyle(color: palette.textSecondary, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        Positioned(
          top: -8,
          right: -8,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: palette.textMuted,
                shape: BoxShape.circle,
                border: Border.all(color: palette.background, width: 2),
              ),
              child: Icon(Icons.close, color: palette.background, size: 12),
            ),
          ),
        ),
      ],
    );
  }
}

class _BasicCancelToken {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  void cancel() => _cancelled = true;
}

class _BasicRenderEntry {
  const _BasicRenderEntry._({this.dividerDate, this.message, this.showTime = false});

  factory _BasicRenderEntry.divider(DateTime date) => _BasicRenderEntry._(dividerDate: date);

  factory _BasicRenderEntry.message(BasicMessage message, bool showTime) =>
      _BasicRenderEntry._(message: message, showTime: showTime);

  final DateTime? dividerDate;
  final BasicMessage? message;
  final bool showTime;

  bool get isDivider => dividerDate != null;
}

class _BasicDateDividerPill extends StatelessWidget {
  const _BasicDateDividerPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: PaletteScope.of(context).textPrimary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_today, color: PaletteScope.of(context).textMuted, size: 11),
            const SizedBox(width: 6),
            Text(text,
                style: TextStyle(
                    color: PaletteScope.of(context).textSecondary, fontSize: 11.5, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _BasicRoundIconButton extends StatelessWidget {
  const _BasicRoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(color: PaletteScope.of(context).surfaceAlt, shape: BoxShape.circle),
        child: Icon(icon, color: PaletteScope.of(context).textSecondary, size: 16),
      ),
    );
  }
}

class _BasicDrawerMenuItem extends StatelessWidget {
  const _BasicDrawerMenuItem({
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
                  Text(title,
                      style: TextStyle(
                          color: PaletteScope.of(context).textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle!,
                        style: TextStyle(color: PaletteScope.of(context).textFaint, fontSize: 12)),
                  ],
                ],
              ),
            ),
            if (trailingText != null) ...[
              Text(trailingText!,
                  style: TextStyle(color: PaletteScope.of(context).textSecondary, fontSize: 13)),
              const SizedBox(width: 4),
            ],
            if (showChevron) Icon(Icons.chevron_right, color: PaletteScope.of(context).textFaint, size: 18),
          ],
        ),
      ),
    );
  }
}

class _BasicSheetActionTile extends StatelessWidget {
  const _BasicSheetActionTile({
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
        decoration:
            BoxDecoration(color: PaletteScope.of(context).surfaceAlt, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(color: color, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _BasicBubble extends StatelessWidget {
  const _BasicBubble({
    required this.text,
    required this.isUser,
    required this.bubbleColor,
    this.attachmentPath,
    this.attachmentType,
    this.onTapImage,
  });

  final String text;
  final bool isUser;
  final Color bubbleColor;
  final String? attachmentPath;
  final TalkAttachmentType? attachmentType;

  /// 말풍선 속 이미지를 눌렀을 때 확대 뷰어로 여는 콜백.
  final VoidCallback? onTapImage;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (attachmentType == TalkAttachmentType.image && attachmentPath != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: GestureDetector(
                onTap: onTapImage,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(attachmentPath!), width: 160, height: 160, fit: BoxFit.cover),
                ),
              ),
            )
          else if (attachmentPath != null)
            Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(color: bubbleColor, borderRadius: BorderRadius.circular(10)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.description_outlined,
                    color: PaletteScope.of(context).textSecondary,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      attachmentPath!.split(Platform.pathSeparator).last,
                      style: TextStyle(color: PaletteScope.of(context).textSecondary, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          if (text.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: bubbleColor, borderRadius: BorderRadius.circular(16)),
              child: isUser
                  ? SelectableText(
                      text,
                      style: TextStyle(
                          color: PaletteScope.of(context).textPrimary, fontSize: 14.5, height: 1.35),
                    )
                  : BasicMarkdownText(
                      text,
                      textStyle: TextStyle(
                          color: PaletteScope.of(context).textPrimary, fontSize: 14.5, height: 1.35),
                    ),
            ),
        ],
      ),
    );
  }
}

class _BasicTypingIndicator extends StatelessWidget {
  const _BasicTypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: PaletteScope.of(context).surfaceAlt,
        borderRadius: BorderRadius.circular(16),
      ),
      child: SizedBox(
        width: 40,
        height: 20,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: PaletteScope.of(context).textFaint,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 첨부 이미지를 전체 화면으로 보여주는 뷰어. 핀치 줌이 되고, 배경을 누르거나
/// X를 누르면 닫힌다.
class _BasicImageViewer extends StatelessWidget {
  const _BasicImageViewer({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Center(
          child: InteractiveViewer(
            minScale: 1.0,
            maxScale: 4.0,
            child: Image.file(File(path)),
          ),
        ),
      ),
    );
  }
}
