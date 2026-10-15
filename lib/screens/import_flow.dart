import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/db/database.dart';
import '../data/import/character_card_parser.dart';
import '../data/import/plot_import_service.dart';
import '../data/repositories/lorebook_repository.dart';
import '../data/repositories/plot_repository.dart';
import '../data/theme/palette_scope.dart';
import '../l10n/app_localizations.dart';
import 'plot_edit_screen.dart';

/// 캐릭터 카드 하나를 앱 DB로 가져오는 공용 흐름(새 플롯으로 만들기 / 기존 플롯에 병합).
///
/// 제작 탭의 SillyTavern 카드 가져오기와 같은 시트·서비스를 쓰지만, 탐색 탭(Chub/
/// 웹 복제)에서도 재사용할 수 있게 별도 함수로 뽑아뒀다. 취소하면 아무 것도 하지 않는다.
Future<void> runCardImportFlow(BuildContext context, ParsedCharacterCard card) async {
  final l10n = AppLocalizations.of(context)!;
  final p = PaletteScope.of(context);
  final lorebookRepository = LorebookRepository(AppDatabase.instance);

  final targetChoice = await _pickImportTargetPlotId(context);
  if (targetChoice == null || !context.mounted) return; // null = 취소됨
  final targetPlotId = targetChoice == -1 ? null : targetChoice; // null = 새 플롯

  int? mergeLorebookId;
  if (targetPlotId != null && card.loreEntries.isNotEmpty) {
    final linked = await lorebookRepository.watchLinkedLorebooks(targetPlotId).first;
    if (linked.isNotEmpty && context.mounted) {
      mergeLorebookId = await showModalBottomSheet<int?>(
        context: context,
        backgroundColor: p.surface,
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
                      l10n.createTabImportLorebookTargetSheetTitle,
                      style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.add_circle_outline, color: p.textPrimary),
                  title: Text(l10n.createTabImportLorebookTargetNew, style: TextStyle(color: p.textPrimary)),
                  onTap: () => Navigator.of(sheetContext).pop(),
                ),
                Divider(color: p.border, height: 1),
                for (final lorebook in linked)
                  ListTile(
                    title: Text(lorebook.title, style: TextStyle(color: p.textPrimary)),
                    onTap: () => Navigator.of(sheetContext).pop(lorebook.id),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      );
      if (!context.mounted) return;
    }
  }

  final result = targetPlotId == null
      ? await PlotImportService(AppDatabase.instance).importAsNewPlot(card)
      : await PlotImportService(AppDatabase.instance).mergeIntoPlot(
          targetPlotId,
          card,
          mergeLorebookId: mergeLorebookId,
        );
  if (!context.mounted) return;
  if (!result.hadIntro) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.createTabNoIntroWarning),
        duration: const Duration(seconds: 5),
      ),
    );
  }
  await Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => PlotEditScreen(plotId: result.plotId)),
  );
}


/// 가져올 위치(새 플롯 / 기존 플롯)를 고르는 시트. 취소하면 null, 새로 만들기면 -1,
/// 기존 플롯이면 그 plotId를 돌려준다.
Future<int?> _pickImportTargetPlotId(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final p = PaletteScope.of(context);
  final plots = await PlotRepository(AppDatabase.instance).watchAll().first;
  if (!context.mounted) return null;
  return showModalBottomSheet<int?>(
    context: context,
    backgroundColor: p.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    isScrollControlled: true,
    builder: (sheetContext) {
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.createTabImportTargetSheetTitle,
                    style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.add_circle_outline, color: p.textPrimary),
                title: Text(l10n.createTabImportTargetNewPlot, style: TextStyle(color: p.textPrimary)),
                onTap: () => Navigator.of(sheetContext).pop(-1),
              ),
              Divider(color: p.border, height: 1),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: plots.length,
                  itemBuilder: (context, index) {
                    final plot = plots[index].plot;
                    return ListTile(
                      title: Text(plot.title, style: TextStyle(color: p.textPrimary)),
                      onTap: () => Navigator.of(sheetContext).pop(plot.id),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

/// 다중 캐릭터 플롯(제타 등)의 가져오기 흐름. 취소/실패하면 false.
Future<bool> runMultiCharacterImportFlow(
  BuildContext context,
  PlotImportService importService, {
  required String title,
  required String description,
  String creatorNotes = '',
  List<String> hashtags = const [],
  Uint8List? coverBytes,
  required List<ImportedCharacter> characters,
  required List<ImportedIntroVersion> introVersions,
}) async {
  final targetChoice = await _pickImportTargetPlotId(context);
  if (targetChoice == null || !context.mounted) return false;
  try {
    final result = await importService.importMultiCharacterPlot(
      title: title,
      description: description,
      creatorNotes: creatorNotes,
      hashtags: hashtags,
      coverBytes: coverBytes,
      characters: characters,
      introVersions: introVersions,
      targetPlotId: targetChoice == -1 ? null : targetChoice,
    );
    if (!context.mounted) return true;
    if (!result.hadIntro) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.createTabNoIntroWarning),
          duration: const Duration(seconds: 5),
        ),
      );
    }
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PlotEditScreen(plotId: result.plotId)),
    );
    return true;
  } catch (e) {
    if (!context.mounted) return false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.createTabImportFailureMessage(e))),
    );
    return false;
  }
}