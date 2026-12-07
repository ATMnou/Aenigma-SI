import 'package:flutter/material.dart';

import '../data/db/database.dart';
import '../data/import/character_card_parser.dart';
import '../data/theme/palette_scope.dart';
import '../l10n/app_localizations.dart';

/// 플롯 편집 화면(스토리챗/비주얼 노벨)이 함께 쓰는 '고급 지침' 입력 상태.
class PlotInstructionsForm {
  final systemPrompt = TextEditingController();
  final postHistory = TextEditingController();
  final depthPrompt = TextEditingController();
  final depth = TextEditingController(text: '${CardInstructions.defaultDepth}');

  /// 화면에서 고르지는 않고, 카드에서 가져온 값을 저장할 때 그대로 유지한다.
  String _depthRole = 'system';

  void load(Plot plot) {
    systemPrompt.text = plot.systemPrompt;
    postHistory.text = plot.postHistoryInstructions;
    depthPrompt.text = plot.depthPrompt;
    depth.text = '${plot.depthPromptDepth}';
    _depthRole = plot.depthPromptRole;
  }

  CardInstructions get value {
    final parsedDepth = int.tryParse(depth.text.trim());
    return CardInstructions(
      systemPrompt: systemPrompt.text.trim(),
      postHistoryInstructions: postHistory.text.trim(),
      depthPrompt: depthPrompt.text.trim(),
      depthPromptDepth: parsedDepth != null && parsedDepth >= 0 ? parsedDepth : CardInstructions.defaultDepth,
      depthPromptRole: _depthRole,
    );
  }

  void dispose() {
    systemPrompt.dispose();
    postHistory.dispose();
    depthPrompt.dispose();
    depth.dispose();
  }
}

/// 대부분의 플롯은 쓰지 않는 항목이라 평소에는 접어둔다.
class PlotInstructionsSection extends StatelessWidget {
  const PlotInstructionsSection({super.key, required this.form});

  final PlotInstructionsForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = PaletteScope.of(context);
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: !form.value.isEmpty,
        shape: const Border(),
        iconColor: palette.primary,
        collapsedIconColor: palette.textMuted,
        tilePadding: const EdgeInsets.symmetric(horizontal: 14),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        title: Text(
          l10n.plotInstructionsTitle,
          style: TextStyle(color: palette.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          l10n.plotInstructionsDescription,
          style: TextStyle(color: palette.textFaint, fontSize: 12),
        ),
        children: [
          _field(context, l10n.plotInstructionsSystemPromptLabel, form.systemPrompt,
              hint: l10n.plotInstructionsSystemPromptHint),
          const SizedBox(height: 16),
          _field(context, l10n.plotInstructionsPostHistoryLabel, form.postHistory,
              hint: l10n.plotInstructionsPostHistoryHint),
          const SizedBox(height: 16),
          _field(context, l10n.plotInstructionsDepthPromptLabel, form.depthPrompt,
              hint: l10n.plotInstructionsDepthPromptHint),
          const SizedBox(height: 16),
          _field(context, l10n.instructionDepthLabel, form.depth, number: true),
        ],
      ),
    );
  }

  Widget _field(
    BuildContext context,
    String label,
    TextEditingController controller, {
    String? hint,
    bool number = false,
  }) {
    final palette = PaletteScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: palette.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          minLines: number ? 1 : 2,
          maxLines: number ? 1 : 8,
          keyboardType: number ? TextInputType.number : TextInputType.multiline,
          style: TextStyle(color: palette.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: palette.textFaint, fontSize: 12),
            filled: true,
            fillColor: palette.background,
            contentPadding: const EdgeInsets.all(12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: palette.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: palette.primary),
            ),
          ),
        ),
      ],
    );
  }
}
