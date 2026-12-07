import 'package:flutter/material.dart';

import '../data/db/database.dart';
import '../data/theme/palette_scope.dart';
import '../l10n/app_localizations.dart';

/// 채팅 드로어의 '작가 노트' 편집 시트. 저장을 누르면 [onSave]를 부르고 닫힌다.
class AuthorNoteSheet extends StatefulWidget {
  const AuthorNoteSheet({super.key, required this.note, required this.depth, required this.onSave});

  final String note;
  final int depth;
  final Future<void> Function(String note, int depth) onSave;

  @override
  State<AuthorNoteSheet> createState() => _AuthorNoteSheetState();
}

class _AuthorNoteSheetState extends State<AuthorNoteSheet> {
  late final _noteController = TextEditingController(text: widget.note);
  late final _depthController = TextEditingController(text: '${widget.depth}');

  @override
  void dispose() {
    _noteController.dispose();
    _depthController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final depth = int.tryParse(_depthController.text.trim());
    await widget.onSave(_noteController.text.trim(), depth != null && depth >= 0 ? depth : widget.depth);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = PaletteScope.of(context);
    return _SheetFrame(
      title: l10n.chatDrawerAuthorNoteTitle,
      description: l10n.chatAuthorNoteDescription,
      actions: [_PrimaryButton(label: l10n.chatSheetSaveButton, onPressed: _save)],
      children: [
        _SheetTextField(controller: _noteController, hint: l10n.chatAuthorNoteHint),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(l10n.instructionDepthLabel, style: TextStyle(color: palette.textPrimary, fontSize: 14)),
            ),
            const SizedBox(width: 12),
            SizedBox(width: 72, child: _SheetTextField(controller: _depthController, number: true)),
          ],
        ),
      ],
    );
  }
}

/// 채팅 드로어의 '기억 보기' 시트. 자동 요약을 직접 고치거나 원본 대화에서 다시 만든다.
class ChatMemorySheet extends StatefulWidget {
  const ChatMemorySheet({super.key, required this.memory, required this.onSave, required this.onRegenerate});

  final ChatMemorySummary? memory;
  final Future<void> Function(String text) onSave;

  /// 새로 만든 요약을 돌려준다. 요약할 대화가 없으면 null.
  final Future<String?> Function() onRegenerate;

  @override
  State<ChatMemorySheet> createState() => _ChatMemorySheetState();
}

class _ChatMemorySheetState extends State<ChatMemorySheet> {
  late final _controller = TextEditingController(text: widget.memory?.summaryText ?? '');
  late String _savedText = widget.memory?.summaryText ?? '';
  late bool _edited = widget.memory?.pinnedText != null;
  bool _busy = false;
  String? _message;

  bool get _hasUnsavedChange => _controller.text.trim() != _savedText.trim();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // 그대로 저장하면 자동 요약이 고정돼버리므로, 실제로 고쳤을 때만 저장한다.
    if (_hasUnsavedChange) await widget.onSave(_controller.text);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _regenerate() async {
    final l10n = AppLocalizations.of(context)!;
    final palette = PaletteScope.of(context);
    if (_edited || _hasUnsavedChange) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: palette.surface,
          content: Text(l10n.chatMemoryRegenerateConfirm, style: TextStyle(color: palette.textPrimary)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel, style: TextStyle(color: palette.textMuted)),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.chatMemoryRegenerateButton, style: TextStyle(color: palette.primary)),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    String? message;
    try {
      final text = await widget.onRegenerate();
      if (!mounted) return;
      if (text == null) {
        message = l10n.chatMemoryRegenerateNothing;
      } else {
        _controller.text = text;
        _savedText = text;
        _edited = false;
      }
    } catch (e) {
      message = l10n.chatGenerateFailureMessage(e);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = PaletteScope.of(context);
    return _SheetFrame(
      title: l10n.chatMemorySheetTitle,
      description: l10n.chatMemoryEditDescription,
      actions: [
        TextButton(
          onPressed: _busy ? null : _regenerate,
          child: _busy
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: palette.textMuted),
                )
              : Text(l10n.chatMemoryRegenerateButton, style: TextStyle(color: palette.textSecondary)),
        ),
        const SizedBox(width: 8),
        _PrimaryButton(label: l10n.chatSheetSaveButton, onPressed: _busy ? null : _save),
      ],
      children: [
        _SheetTextField(controller: _controller, hint: l10n.chatMemoryEmptyMessage, enabled: !_busy),
        if (_message != null) ...[
          const SizedBox(height: 8),
          Text(_message!, style: TextStyle(color: palette.danger, fontSize: 12)),
        ],
      ],
    );
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.description,
    required this.children,
    required this.actions,
  });

  final String title;
  final String description;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        // 키보드가 올라와도 입력란과 저장 버튼이 가려지지 않게 한다.
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(description, style: TextStyle(color: palette.textFaint, fontSize: 12, height: 1.4)),
            const SizedBox(height: 12),
            ...children,
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
          ],
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context);
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(backgroundColor: palette.primary, foregroundColor: palette.textPrimary),
      child: Text(label),
    );
  }
}

class _SheetTextField extends StatelessWidget {
  const _SheetTextField({required this.controller, this.hint, this.number = false, this.enabled = true});

  final TextEditingController controller;
  final String? hint;
  final bool number;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context);
    OutlineInputBorder border(Color color) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: color));
    return TextField(
      controller: controller,
      enabled: enabled,
      minLines: number ? 1 : 4,
      maxLines: number ? 1 : 12,
      keyboardType: number ? TextInputType.number : TextInputType.multiline,
      textAlign: number ? TextAlign.center : TextAlign.start,
      style: TextStyle(color: palette.textPrimary, fontSize: 14, height: number ? null : 1.5),
      decoration: InputDecoration(
        hintText: hint,
        hintMaxLines: 3,
        hintStyle: TextStyle(color: palette.textFaint, fontSize: 13),
        filled: true,
        fillColor: palette.background,
        contentPadding: const EdgeInsets.all(12),
        disabledBorder: border(palette.border),
        enabledBorder: border(palette.border),
        focusedBorder: border(palette.primary),
      ),
    );
  }
}
