import 'package:flutter/material.dart';

import '../../data/plugins/plot_plugin_settings.dart';
import '../../data/plugins/plugin_state.dart';
import '../../data/theme/color_palette.dart';
import '../../data/theme/palette_scope.dart';
import '../../l10n/app_localizations.dart';
import 'plugin_ui.dart';

/// 플러그인 탭의 안내 문구(인트로 탭에서 설정하라는 등)에 쓰는 파란색.
const Color pluginInfoBlue = Color(0xFF4DA3FF);

/// 플롯 편집 > 플러그인 탭. 설정은 부모 화면이 들고 있다가 '저장'을 누를 때 함께 저장한다.
class PlotPluginTab extends StatefulWidget {
  const PlotPluginTab({super.key, required this.settings, required this.onChanged});

  final PlotPluginSettings settings;
  final ValueChanged<PlotPluginSettings> onChanged;

  @override
  State<PlotPluginTab> createState() => _PlotPluginTabState();
}

class _PlotPluginTabState extends State<PlotPluginTab> with AutomaticKeepAliveClientMixin {
  final _storyEventsKey = GlobalKey();
  final _worldKey = GlobalKey();
  int _selectedCategory = 0;

  ColorPalette get _p => PaletteScope.of(context);
  PlotPluginSettings get _s => widget.settings;

  @override
  bool get wantKeepAlive => true;

  void _update(PlotPluginSettings next) => widget.onChanged(next);

  void _jumpTo(int index) {
    setState(() => _selectedCategory = index);
    final target = (index == 0 ? _storyEventsKey : _worldKey).currentContext;
    if (target != null) {
      Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  Future<void> _addTrigger() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _p.surface,
        title: Text(l10n.pluginSuddenEventAddTrigger, style: TextStyle(color: _p.textPrimary)),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          minLines: 1,
          maxLength: 100,
          style: TextStyle(color: _p.textPrimary),
          decoration: InputDecoration(
            hintText: l10n.pluginSuddenEventTriggerHint,
            hintStyle: TextStyle(color: _p.textFaint, fontSize: 13),
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: _p.border)),
            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: _p.primary)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel, style: TextStyle(color: _p.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n.commonAdd, style: TextStyle(color: _p.primary)),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    _update(_s.copyWith(suddenEventTriggers: [..._s.suddenEventTriggers, result]));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              _CategoryChip(
                label: l10n.pluginCategoryStoryEvents,
                selected: _selectedCategory == 0,
                onTap: () => _jumpTo(0),
              ),
              const SizedBox(width: 8),
              _CategoryChip(
                label: l10n.pluginCategoryWorld,
                selected: _selectedCategory == 1,
                onTap: () => _jumpTo(1),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: _p.border),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.pluginTabTitle,
                  style: TextStyle(color: _p.textPrimary, fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(l10n.pluginTabDescription, style: TextStyle(color: _p.textFaint, fontSize: 12, height: 1.45)),
                const SizedBox(height: 20),
                _SectionTitle(key: _storyEventsKey, text: l10n.pluginCategoryStoryEvents),
                _PluginCard(
                  title: l10n.pluginSuddenEventTitle,
                  description: l10n.pluginSuddenEventDescription,
                  help: l10n.pluginSuddenEventHelp,
                  value: _s.suddenEventEnabled,
                  onChanged: (v) => _update(_s.copyWith(suddenEventEnabled: v)),
                  expanded: _buildTriggers(l10n),
                ),
                _PluginCard(
                  title: l10n.pluginEndingTitle,
                  description: l10n.pluginEndingDescription,
                  help: l10n.pluginEndingHelp,
                  value: _s.endingEnabled,
                  onChanged: (v) => _update(_s.copyWith(endingEnabled: v)),
                ),
                _PluginCard(
                  title: l10n.pluginDiceTitle,
                  description: l10n.pluginDiceDescription,
                  help: l10n.pluginDiceHelp,
                  value: _s.diceEnabled,
                  onChanged: (v) => _update(_s.copyWith(diceEnabled: v)),
                  expanded: _buildDiceOptions(l10n),
                ),
                _PluginCard(
                  title: l10n.pluginQuestTitle,
                  description: l10n.pluginQuestDescription,
                  help: l10n.pluginQuestHelp,
                  value: _s.questEnabled,
                  onChanged: (v) => _update(_s.copyWith(questEnabled: v)),
                  expanded: _InfoText(l10n.pluginQuestIntroHint),
                ),
                const SizedBox(height: 12),
                _SectionTitle(key: _worldKey, text: l10n.pluginCategoryWorld),
                _PluginCard(
                  title: l10n.pluginClockTitle,
                  description: l10n.pluginClockDescription,
                  help: l10n.pluginClockHelp,
                  value: _s.clockEnabled,
                  onChanged: (v) => _update(_s.copyWith(clockEnabled: v)),
                  expanded: _buildClockOptions(l10n),
                ),
                _PluginCard(
                  title: l10n.pluginTierListTitle,
                  description: l10n.pluginTierListDescription,
                  help: l10n.pluginTierListHelp,
                  value: _s.tierListEnabled,
                  onChanged: (v) => _update(_s.copyWith(tierListEnabled: v)),
                  expanded: _InfoText(l10n.pluginTierListIntroHint),
                ),
                _PluginCard(
                  title: l10n.pluginLovelineTitle,
                  description: l10n.pluginLovelineDescription,
                  help: l10n.pluginLovelineHelp,
                  value: _s.lovelineEnabled,
                  onChanged: (v) => _update(_s.copyWith(lovelineEnabled: v)),
                  expanded: _InfoText(l10n.pluginLovelineIntroHint),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTriggers(AppLocalizations l10n) {
    final triggers = _s.suddenEventTriggers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.pluginSuddenEventTriggersTitle,
            style: TextStyle(color: _p.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(
          l10n.pluginSuddenEventTriggersDescription(suddenEventMaxTriggers),
          style: TextStyle(color: _p.textFaint, fontSize: 12),
        ),
        const SizedBox(height: 12),
        if (triggers.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: BoxDecoration(color: _p.surfaceAlt, borderRadius: BorderRadius.circular(10)),
            child: Text(
              l10n.pluginSuddenEventTriggersEmpty,
              textAlign: TextAlign.center,
              style: TextStyle(color: _p.textMuted, fontSize: 13, height: 1.4),
            ),
          )
        else
          for (var i = 0; i < triggers.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
              decoration: BoxDecoration(color: _p.surfaceAlt, borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  Text('${i + 1}', style: TextStyle(color: _p.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(triggers[i], style: TextStyle(color: _p.textPrimary, fontSize: 13.5))),
                  IconButton(
                    icon: Icon(Icons.close, size: 18, color: _p.textMuted),
                    onPressed: () => _update(_s.copyWith(suddenEventTriggers: [...triggers]..removeAt(i))),
                  ),
                ],
              ),
            ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: triggers.length >= suddenEventMaxTriggers ? null : _addTrigger,
            style: TextButton.styleFrom(
              backgroundColor: _p.surfaceAlt,
              foregroundColor: _p.textPrimary,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(l10n.pluginSuddenEventAddTrigger, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }

  Widget _buildDiceOptions(AppLocalizations l10n) {
    final frequent = _s.diceFrequency == DiceFrequency.frequent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _SegmentButton(
                label: l10n.pluginDiceFrequent,
                selected: frequent,
                onTap: () => _update(_s.copyWith(diceFrequency: DiceFrequency.frequent)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SegmentButton(
                label: l10n.pluginDiceCritical,
                selected: !frequent,
                onTap: () => _update(_s.copyWith(diceFrequency: DiceFrequency.critical)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          frequent ? l10n.pluginDiceFrequentCaption : l10n.pluginDiceCriticalCaption,
          style: TextStyle(color: _p.textFaint, fontSize: 12),
        ),
        const SizedBox(height: 16),
        Text(l10n.pluginDiceThemeTitle,
            style: TextStyle(color: _p.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        for (final theme in DiceTheme.values) _buildThemeTile(l10n, theme),
      ],
    );
  }

  Widget _buildThemeTile(AppLocalizations l10n, DiceTheme theme) {
    final selected = _s.diceTheme == theme;
    final style = DiceThemeStyle.of(theme);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _update(_s.copyWith(diceTheme: theme)),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
          decoration: BoxDecoration(
            color: selected ? _p.primary.withValues(alpha: 0.16) : _p.surfaceAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? _p.primary : Colors.transparent),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: style.gradient),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.casino_outlined, color: style.accent, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  PluginLabels.diceTheme(l10n, theme),
                  style: TextStyle(color: _p.textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              TextButton(
                onPressed: () => showDiceThemePreview(context, theme),
                child: Text(l10n.pluginDicePreview, style: TextStyle(color: _p.textMuted, fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClockOptions(AppLocalizations l10n) {
    final preview = defaultPluginClock;
    final date = PluginLabels.clockDate(context, preview, _s);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(color: _p.surfaceAlt, borderRadius: BorderRadius.circular(10)),
          child: Column(
            children: [
              if (_s.clockShowTime)
                Text(
                  PluginLabels.clockTime(preview),
                  style: TextStyle(color: _p.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              if (date.isNotEmpty) Text(date, style: TextStyle(color: _p.textSecondary, fontSize: 11)),
              if (!_s.clockShowTime && date.isEmpty) Text('—', style: TextStyle(color: _p.textFaint)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(l10n.pluginClockDisplayItems,
            style: TextStyle(color: _p.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
        _ToggleRow(
          label: l10n.pluginClockShowYear,
          value: _s.clockShowYear,
          onChanged: (v) => _update(_s.copyWith(clockShowYear: v)),
        ),
        _ToggleRow(
          label: l10n.pluginClockShowMonthDay,
          value: _s.clockShowMonthDay,
          onChanged: (v) => _update(_s.copyWith(clockShowMonthDay: v)),
        ),
        _ToggleRow(
          label: l10n.pluginClockShowWeekday,
          value: _s.clockShowWeekday,
          onChanged: (v) => _update(_s.copyWith(clockShowWeekday: v)),
        ),
        _ToggleRow(
          label: l10n.pluginClockShowTime,
          value: _s.clockShowTime,
          onChanged: (v) => _update(_s.copyWith(clockShowTime: v)),
        ),
        const SizedBox(height: 6),
        _InfoText(l10n.pluginClockIntroHint),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? p.surfaceAlt : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? p.surfaceAlt : p.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? p.textPrimary : p.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: TextStyle(color: PaletteScope.of(context).textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// 플러그인 하나의 카드. 켜면 [expanded](세부 옵션)가 구분선 아래에 펼쳐진다.
class _PluginCard extends StatelessWidget {
  const _PluginCard({
    required this.title,
    required this.description,
    required this.help,
    required this.value,
    required this.onChanged,
    this.expanded,
  });

  final String title;
  final String description;
  final String help;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? expanded;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => PluginHelpSheet.show(context, title: title, body: help),
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: Icon(Icons.help, color: p.textFaint, size: 16),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(description, style: TextStyle(color: p.textMuted, fontSize: 12, height: 1.4)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: value,
                  onChanged: onChanged,
                  activeThumbColor: Colors.white,
                  activeTrackColor: p.primary,
                ),
              ],
            ),
          ),
          if (value && expanded != null) ...[
            Divider(height: 1, color: p.border),
            Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 16), child: expanded!),
          ],
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    return Row(
      children: [
        Expanded(child: Text(label, style: TextStyle(color: p.textPrimary, fontSize: 14))),
        Switch(value: value, onChanged: onChanged, activeThumbColor: Colors.white, activeTrackColor: p.primary),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? p.primary.withValues(alpha: 0.16) : p.surfaceAlt,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? p.primary : p.border),
        ),
        child: Text(
          label,
          style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _InfoText extends StatelessWidget {
  const _InfoText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(color: pluginInfoBlue, fontSize: 12, height: 1.4));
  }
}
