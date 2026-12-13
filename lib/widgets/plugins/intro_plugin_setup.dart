import 'package:flutter/material.dart';

import '../../data/db/database.dart';
import '../../data/plugins/plot_plugin_settings.dart';
import '../../data/plugins/plugin_state.dart';
import '../../data/repositories/plugin_state_repository.dart';
import '../../data/theme/color_palette.dart';
import '../../data/theme/palette_scope.dart';
import '../../l10n/app_localizations.dart';
import 'plugin_ui.dart';

/// 플롯 편집 > 인트로 탭 위쪽의 '플러그인 초기 설정'. 지금 보고 있는 인트로 버전으로 대화를
/// 시작할 때의 달력·시계/퀘스트/티어 리스트/러브라인 초기값을 정한다(바로 저장된다).
class IntroPluginSetupSection extends StatelessWidget {
  const IntroPluginSetupSection({
    super.key,
    required this.settings,
    required this.introVersion,
    required this.characters,
  });

  final PlotPluginSettings settings;
  final IntroVersion introVersion;
  final List<Character> characters;

  static bool isRelevant(PlotPluginSettings s) =>
      s.clockEnabled || s.questEnabled || s.tierListEnabled || s.lovelineEnabled;

  Future<void> _save(IntroPluginSetup setup) =>
      PluginStateRepository(AppDatabase.instance).setIntroSetup(introVersion.id, setup);

  List<String> get _members => [...characters.map((c) => c.name), pluginUserToken];

  Future<void> _pickClock(BuildContext context, IntroPluginSetup setup) async {
    final current = setup.clock ?? defaultPluginClock;
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (time == null) return;
    await _save(setup.copyWith(clock: DateTime(date.year, date.month, date.day, time.hour, time.minute)));
  }

  @override
  Widget build(BuildContext context) {
    if (!isRelevant(settings)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final p = PaletteScope.of(context);
    final setup = IntroPluginSetup.fromJsonString(introVersion.pluginInitialState);
    final tierList = setup.tierList;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.extension_outlined, color: p.primary, size: 18),
              const SizedBox(width: 6),
              Text(l10n.pluginIntroSetupTitle,
                  style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          Text(l10n.pluginIntroSetupDescription, style: TextStyle(color: p.textFaint, fontSize: 12)),
          const SizedBox(height: 6),
          if (settings.clockEnabled)
            _SetupRow(
              icon: Icons.schedule,
              label: l10n.pluginIntroClockLabel,
              value: () {
                final clock = setup.clock ?? defaultPluginClock;
                return '${PluginLabels.clockDate(context, clock, const PlotPluginSettings())} ${PluginLabels.clockTime(clock)}';
              }(),
              onTap: () => _pickClock(context, setup),
            ),
          if (settings.questEnabled)
            _SetupRow(
              icon: Icons.flag_outlined,
              label: l10n.pluginIntroQuestsLabel,
              value: setup.quests.isEmpty ? l10n.pluginIntroNotSet : l10n.pluginIntroCount(setup.quests.length),
              onTap: () async {
                final result = await Navigator.of(context).push<List<String>>(
                  MaterialPageRoute(builder: (_) => _QuestsEditScreen(initial: setup.quests)),
                );
                if (result != null) await _save(setup.copyWith(quests: result));
              },
            ),
          if (settings.tierListEnabled)
            _SetupRow(
              icon: Icons.leaderboard_outlined,
              label: l10n.pluginTierListTitle,
              value: tierList == null || !tierList.isConfigured
                  ? l10n.pluginIntroRequired
                  : l10n.pluginIntroTierListSummary(
                      tierList.title.trim().isEmpty ? l10n.pluginTierListTitle : tierList.title.trim(),
                      tierList.tiers.length,
                    ),
              warning: tierList == null || !tierList.isConfigured,
              onTap: () async {
                final result = await Navigator.of(context).push<TierListState>(
                  MaterialPageRoute(builder: (_) => _TierListEditScreen(initial: tierList, members: _members)),
                );
                if (result != null) await _save(setup.copyWith(tierList: result));
              },
            ),
          if (settings.lovelineEnabled)
            _SetupRow(
              icon: Icons.favorite_border,
              label: l10n.pluginIntroLovelineLabel,
              value: setup.love.isEmpty ? l10n.pluginIntroNotSet : l10n.pluginIntroCount(setup.love.length),
              onTap: () async {
                final result = await Navigator.of(context).push<List<LovePair>>(
                  MaterialPageRoute(builder: (_) => _LovelineEditScreen(initial: setup.love, members: _members)),
                );
                if (result != null) await _save(setup.copyWith(love: result));
              },
            ),
        ],
      ),
    );
  }
}

class _SetupRow extends StatelessWidget {
  const _SetupRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.warning = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: p.textSecondary, size: 18),
            const SizedBox(width: 10),
            Text(label, style: TextStyle(color: p.textPrimary, fontSize: 14)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: warning ? p.danger : p.textSecondary,
                  fontSize: 13,
                  fontWeight: warning ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: p.textFaint, size: 18),
          ],
        ),
      ),
    );
  }
}

/// `{{user}}`를 '플레이어 (나)'로 바꿔 보여준다.
String _memberLabel(AppLocalizations l10n, String member) =>
    member == pluginUserToken ? l10n.pluginPlayerLabel : member;

InputDecoration _fieldDecoration(ColorPalette p, {String? hint}) => InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: p.textFaint, fontSize: 13),
      filled: true,
      fillColor: p.background,
      isDense: true,
      contentPadding: const EdgeInsets.all(12),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.primary)),
    );

/// 편집 화면 공통 뼈대(닫기 + 저장).
class _EditorScaffold extends StatelessWidget {
  const _EditorScaffold({required this.title, required this.onSave, required this.body});

  final String title;
  final VoidCallback onSave;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: p.textPrimary, size: 22),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(title, style: TextStyle(color: p.textPrimary, fontSize: 17, fontWeight: FontWeight.w600)),
        actions: [
          TextButton(
            onPressed: onSave,
            child: Text(l10n.commonSave, style: TextStyle(color: p.primary, fontSize: 15, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }
}

class _QuestsEditScreen extends StatefulWidget {
  const _QuestsEditScreen({required this.initial});

  final List<String> initial;

  @override
  State<_QuestsEditScreen> createState() => _QuestsEditScreenState();
}

class _QuestsEditScreenState extends State<_QuestsEditScreen> {
  late final List<TextEditingController> _controllers =
      widget.initial.map((q) => TextEditingController(text: q)).toList();

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = PaletteScope.of(context);
    return _EditorScaffold(
      title: l10n.pluginIntroQuestsLabel,
      onSave: () => Navigator.of(context).pop(
        _controllers.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (var i = 0; i < _controllers.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controllers[i],
                      style: TextStyle(color: p.textPrimary, fontSize: 14),
                      decoration: _fieldDecoration(p, hint: l10n.pluginQuestEditorHint),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: p.textMuted, size: 20),
                    onPressed: () => setState(() => _controllers.removeAt(i).dispose()),
                  ),
                ],
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => setState(() => _controllers.add(TextEditingController())),
            style: OutlinedButton.styleFrom(
              foregroundColor: p.textPrimary,
              side: BorderSide(color: p.border),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.add, size: 16),
            label: Text(l10n.pluginQuestEditorAdd),
          ),
        ],
      ),
    );
  }
}

class _TierListEditScreen extends StatefulWidget {
  const _TierListEditScreen({required this.initial, required this.members});

  final TierListState? initial;
  final List<String> members;

  @override
  State<_TierListEditScreen> createState() => _TierListEditScreenState();
}

class _TierListEditScreenState extends State<_TierListEditScreen> {
  late final _titleController = TextEditingController(text: widget.initial?.title ?? '');
  late final _criteriaController = TextEditingController(text: widget.initial?.criteria ?? '');
  late final List<TextEditingController> _tierControllers =
      (widget.initial?.tiers ?? const []).map((t) => TextEditingController(text: t)).toList();

  /// 인물 → 티어 인덱스(_tierControllers 기준). 티어 이름을 고쳐도 배치가 따라가도록 이름이 아니라
  /// 인덱스로 들고 있는다.
  late final Map<String, int> _placement = () {
    final initial = widget.initial;
    final result = <String, int>{};
    if (initial == null) return result;
    initial.placements.forEach((member, tier) {
      final index = initial.tiers.indexOf(tier);
      if (index != -1) result[member] = index;
    });
    return result;
  }();

  /// 등록된 캐릭터 + 플레이어 + (예전에 AI가 올렸던) 그 밖의 인물.
  late final List<String> _members = [
    ...widget.members,
    ...?widget.initial?.placements.keys.where((m) => !widget.members.any((x) => pluginNamesMatch(x, m))),
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _criteriaController.dispose();
    for (final c in _tierControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _removeTier(int index) {
    setState(() {
      _tierControllers.removeAt(index).dispose();
      final updated = <String, int>{};
      _placement.forEach((member, tier) {
        if (tier == index) return;
        updated[member] = tier > index ? tier - 1 : tier;
      });
      _placement
        ..clear()
        ..addAll(updated);
    });
  }

  void _reorderTier(int oldIndex, int newIndex) {
    setState(() {
      final order = List<int>.generate(_tierControllers.length, (i) => i);
      final moved = order.removeAt(oldIndex);
      order.insert(newIndex, moved);
      final controller = _tierControllers.removeAt(oldIndex);
      _tierControllers.insert(newIndex, controller);
      final updated = <String, int>{};
      _placement.forEach((member, tier) => updated[member] = order.indexOf(tier));
      _placement
        ..clear()
        ..addAll(updated);
    });
  }

  void _save() {
    final names = _tierControllers.map((c) => c.text.trim()).toList();
    final keptIndices = [for (var i = 0; i < names.length; i++) if (names[i].isNotEmpty) i];
    final tiers = keptIndices.map((i) => names[i]).toList();
    final placements = <String, String>{};
    for (final member in _members) {
      final tier = _placement[member];
      if (tier != null && keptIndices.contains(tier)) placements[member] = names[tier];
    }
    Navigator.of(context).pop(
      TierListState(
        title: _titleController.text.trim(),
        criteria: _criteriaController.text.trim(),
        tiers: tiers,
        placements: placements,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = PaletteScope.of(context);
    TextStyle label() => TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.w600);
    return _EditorScaffold(
      title: l10n.pluginTierEditorTitle,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.pluginTierEditorNameLabel, style: label()),
          const SizedBox(height: 8),
          TextField(
            controller: _titleController,
            style: TextStyle(color: p.textPrimary, fontSize: 14),
            decoration: _fieldDecoration(p, hint: l10n.pluginTierEditorNameHint),
          ),
          const SizedBox(height: 18),
          Text(l10n.pluginTierEditorCriteriaLabel, style: label()),
          const SizedBox(height: 8),
          TextField(
            controller: _criteriaController,
            maxLines: 4,
            minLines: 2,
            style: TextStyle(color: p.textPrimary, fontSize: 14),
            decoration: _fieldDecoration(p, hint: l10n.pluginTierEditorCriteriaHint),
          ),
          const SizedBox(height: 18),
          Text(l10n.pluginTierEditorTiersLabel, style: label()),
          const SizedBox(height: 8),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: _tierControllers.length,
            onReorderItem: _reorderTier,
            itemBuilder: (context, i) => Padding(
              key: ObjectKey(_tierControllers[i]),
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  ReorderableDragStartListener(
                    index: i,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(Icons.drag_indicator, color: p.textGhost, size: 20),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _tierControllers[i],
                      onChanged: (_) => setState(() {}),
                      style: TextStyle(color: p.textPrimary, fontSize: 14),
                      decoration: _fieldDecoration(p, hint: l10n.pluginTierEditorTierHint),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: p.textMuted, size: 20),
                    onPressed: () => _removeTier(i),
                  ),
                ],
              ),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => setState(() => _tierControllers.add(TextEditingController())),
            style: OutlinedButton.styleFrom(
              foregroundColor: p.textPrimary,
              side: BorderSide(color: p.border),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.add, size: 16),
            label: Text(l10n.pluginTierEditorAddTier),
          ),
          const SizedBox(height: 22),
          Text(l10n.pluginTierEditorMembersLabel, style: label()),
          const SizedBox(height: 4),
          Text(l10n.pluginTierEditorMembersDescription, style: TextStyle(color: p.textFaint, fontSize: 12)),
          const SizedBox(height: 10),
          if (_tierControllers.isEmpty)
            Text(l10n.pluginTierEditorNeedTiers, style: TextStyle(color: p.textMuted, fontSize: 13))
          else
            for (final member in _members)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(_memberLabel(l10n, member), style: TextStyle(color: p.textPrimary, fontSize: 14)),
                    ),
                    DropdownButton<int>(
                      value: _placement[member] ?? -1,
                      dropdownColor: p.surface,
                      style: TextStyle(color: p.textPrimary, fontSize: 13.5),
                      underline: const SizedBox.shrink(),
                      items: [
                        DropdownMenuItem(
                          value: -1,
                          child: Text(l10n.pluginTierEditorUnplaced, style: TextStyle(color: p.textFaint)),
                        ),
                        for (var i = 0; i < _tierControllers.length; i++)
                          DropdownMenuItem(
                            value: i,
                            child: Text(
                              _tierControllers[i].text.trim().isEmpty ? '${i + 1}' : _tierControllers[i].text.trim(),
                            ),
                          ),
                      ],
                      onChanged: (value) => setState(() {
                        if (value == null || value < 0) {
                          _placement.remove(member);
                        } else {
                          _placement[member] = value;
                        }
                      }),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _LoveDraft {
  _LoveDraft(LovePair pair)
      : a = pair.a,
        b = pair.b,
        score = pair.score,
        relation = TextEditingController(text: pair.relation);

  String a;
  String b;
  int score;
  final TextEditingController relation;
}

class _LovelineEditScreen extends StatefulWidget {
  const _LovelineEditScreen({required this.initial, required this.members});

  final List<LovePair> initial;
  final List<String> members;

  @override
  State<_LovelineEditScreen> createState() => _LovelineEditScreenState();
}

class _LovelineEditScreenState extends State<_LovelineEditScreen> {
  late final List<_LoveDraft> _drafts = widget.initial.map(_LoveDraft.new).toList();

  late final List<String> _members = [
    ...widget.members,
    for (final pair in widget.initial)
      for (final name in [pair.a, pair.b])
        if (!widget.members.any((m) => pluginNamesMatch(m, name))) name,
  ].fold<List<String>>([], (list, m) => list.contains(m) ? list : (list..add(m)));

  @override
  void dispose() {
    for (final d in _drafts) {
      d.relation.dispose();
    }
    super.dispose();
  }

  void _add() {
    final first = _members.isNotEmpty ? _members.first : pluginUserToken;
    final second = _members.length > 1 ? _members.last : pluginUserToken;
    setState(() => _drafts.add(_LoveDraft(LovePair(a: first, b: second))));
  }

  void _save() {
    Navigator.of(context).pop([
      for (final d in _drafts)
        if (!pluginNamesMatch(d.a, d.b)) LovePair(a: d.a, b: d.b, relation: d.relation.text.trim(), score: d.score),
    ]);
  }

  Widget _memberDropdown(ColorPalette p, AppLocalizations l10n, String value, ValueChanged<String> onChanged) {
    return DropdownButton<String>(
      value: _members.contains(value) ? value : null,
      isExpanded: true,
      dropdownColor: p.surface,
      style: TextStyle(color: p.textPrimary, fontSize: 13.5),
      underline: const SizedBox.shrink(),
      items: [
        for (final m in _members)
          DropdownMenuItem(value: m, child: Text(_memberLabel(l10n, m), overflow: TextOverflow.ellipsis)),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = PaletteScope.of(context);
    return _EditorScaffold(
      title: l10n.pluginIntroLovelineLabel,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_drafts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(l10n.pluginLoveEditorEmpty, style: TextStyle(color: p.textMuted, fontSize: 13)),
            ),
          for (var i = 0; i < _drafts.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.fromLTRB(14, 6, 6, 12),
              decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _memberDropdown(p, l10n, _drafts[i].a, (v) => setState(() => _drafts[i].a = v))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(Icons.favorite, color: Colors.pinkAccent.shade100, size: 18),
                      ),
                      Expanded(child: _memberDropdown(p, l10n, _drafts[i].b, (v) => setState(() => _drafts[i].b = v))),
                      IconButton(
                        icon: Icon(Icons.close, color: p.textMuted, size: 20),
                        onPressed: () => setState(() => _drafts.removeAt(i).relation.dispose()),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: TextField(
                      controller: _drafts[i].relation,
                      style: TextStyle(color: p.textPrimary, fontSize: 14),
                      decoration: _fieldDecoration(p, hint: l10n.pluginLoveEditorRelationHint)
                          .copyWith(labelText: l10n.pluginLoveEditorRelationLabel, labelStyle: TextStyle(color: p.textMuted)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      SizedBox(
                        width: 96,
                        child: Text(
                          l10n.pluginLoveEditorScoreLabel(_drafts[i].score),
                          style: TextStyle(color: p.textSecondary, fontSize: 12.5),
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: _drafts[i].score.toDouble(),
                          min: 0,
                          max: 100,
                          divisions: 20,
                          activeColor: Colors.pinkAccent.shade100,
                          onChanged: (v) => setState(() => _drafts[i].score = v.round()),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          OutlinedButton.icon(
            onPressed: _add,
            style: OutlinedButton.styleFrom(
              foregroundColor: p.textPrimary,
              side: BorderSide(color: p.border),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.add, size: 16),
            label: Text(l10n.pluginLoveEditorAdd),
          ),
        ],
      ),
    );
  }
}
