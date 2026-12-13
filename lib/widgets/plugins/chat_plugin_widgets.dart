import 'package:flutter/material.dart';

import '../../data/db/database.dart';
import '../../data/plugins/plot_plugin_settings.dart';
import '../../data/plugins/plugin_state.dart';
import '../../data/repositories/plot_ending_repository.dart';
import '../../data/theme/palette_scope.dart';
import '../../l10n/app_localizations.dart';
import '../local_avatar.dart';
import 'plugin_ui.dart';

/// 티어 리스트/러브라인에 적힌 이름을 화면에 그릴 이름과 아바타로 바꾼 결과.
class PluginMember {
  const PluginMember({required this.name, this.imagePath});

  final String name;
  final String? imagePath;
}

typedef PluginMemberLookup = PluginMember Function(String rawName);

/// 채팅 목록 위에 고정되는 줄: 왼쪽에 달력·시계, 오른쪽에 최근 퀘스트.
class PluginStatusBar extends StatelessWidget {
  const PluginStatusBar({
    super.key,
    required this.settings,
    required this.state,
    required this.onOpenQuests,
  });

  final PlotPluginSettings settings;
  final PluginState state;
  final VoidCallback onOpenQuests;

  bool get _showClock => settings.clockEnabled;
  bool get _showQuest => settings.questEnabled;

  @override
  Widget build(BuildContext context) {
    if (!_showClock && !_showQuest) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_showClock) _ClockBadge(time: state.clock ?? defaultPluginClock, settings: settings),
          const Spacer(),
          if (_showQuest) Flexible(flex: 3, child: _QuestPill(state: state, onTap: onOpenQuests)),
        ],
      ),
    );
  }
}

class _ClockBadge extends StatelessWidget {
  const _ClockBadge({required this.time, required this.settings});

  final DateTime time;
  final PlotPluginSettings settings;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    final date = PluginLabels.clockDate(context, time, settings);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (settings.clockShowTime)
            Text(
              PluginLabels.clockTime(time),
              style: TextStyle(color: p.textPrimary, fontSize: 17, fontWeight: FontWeight.bold, height: 1.1),
            ),
          if (date.isNotEmpty) Text(date, style: TextStyle(color: p.textSecondary, fontSize: 10.5)),
        ],
      ),
    );
  }
}

class _QuestPill extends StatelessWidget {
  const _QuestPill({required this.state, required this.onTap});

  final PluginState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    final active = state.activeQuests;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 260),
        padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.pluginQuestCurrentGoal(active.length), style: TextStyle(color: p.textFaint, fontSize: 11)),
                const SizedBox(width: 6),
                Icon(Icons.open_in_full, color: p.textFaint, size: 12),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_box_outline_blank, color: p.textMuted, size: 15),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    active.isEmpty ? l10n.pluginQuestEmptyActive : active.last.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: active.isEmpty ? p.textFaint : p.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 진행 중인 돌발 이벤트 게이지. 방금 끝난 이벤트면 성공/실패 표시를 붙인다.
class SuddenEventGauge extends StatelessWidget {
  const SuddenEventGauge({super.key, required this.event, required this.lookup});

  final SuddenEventState event;
  final PluginMemberLookup lookup;

  static const _barColor = Color(0xFFFF9F43);

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    final owner = event.character.trim().isEmpty ? '' : lookup(event.character).name;
    final finished = !event.isActive;
    final success = event.status == SuddenEventStatus.success;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 6),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: finished ? (success ? Colors.greenAccent : Colors.redAccent) : p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (owner.isNotEmpty) ...[
                Text(owner, style: TextStyle(color: p.textMuted, fontSize: 12)),
                const SizedBox(width: 6),
              ],
              Text(event.gauge, style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
              const Spacer(),
              if (finished)
                Text(
                  success ? l10n.pluginEventSuccess : l10n.pluginEventFail,
                  style: TextStyle(
                    color: success ? Colors.greenAccent : Colors.redAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                )
              else
                Text(l10n.pluginEventTurnsLeft(event.turnsLeft), style: TextStyle(color: p.textMuted, fontSize: 12)),
              const SizedBox(width: 10),
              Text('${event.value}%', style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final targetX = width * event.target / 100;
              return SizedBox(
                height: 30,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 4,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: event.value / 100,
                          minHeight: 8,
                          color: _barColor,
                          backgroundColor: p.surfaceAlt,
                        ),
                      ),
                    ),
                    Positioned(
                      left: (targetX - 2).clamp(0, width - 4),
                      top: 0,
                      child: Container(width: 4, height: 16, decoration: BoxDecoration(color: p.textPrimary, borderRadius: BorderRadius.circular(2))),
                    ),
                    Positioned(left: 0, top: 16, child: Text('0', style: TextStyle(color: p.textFaint, fontSize: 10))),
                    Positioned(
                      left: (targetX - 10).clamp(12, width - 34),
                      top: 16,
                      child: SizedBox(
                        width: 20,
                        child: Text('${event.target}',
                            textAlign: TextAlign.center, style: TextStyle(color: p.textSecondary, fontSize: 10)),
                      ),
                    ),
                    Positioned(right: 0, top: 16, child: Text('100', style: TextStyle(color: p.textFaint, fontSize: 10))),
                  ],
                ),
              );
            },
          ),
          if (event.goal.isNotEmpty || event.reason.isNotEmpty) const SizedBox(height: 4),
          if (event.reason.isNotEmpty)
            Text(event.reason, style: TextStyle(color: p.textSecondary, fontSize: 12, height: 1.35))
          else if (event.goal.isNotEmpty)
            Text(event.goal, style: TextStyle(color: p.textMuted, fontSize: 12, height: 1.35)),
        ],
      ),
    );
  }
}

/// 턴 아래의 작은 알림 한 줄.
class PluginNoticeLine extends StatelessWidget {
  const PluginNoticeLine({super.key, required this.notice, required this.lookup});

  final PluginNotice notice;
  final PluginMemberLookup lookup;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    final color = switch (notice.type) {
      PluginNoticeType.eventSuccess || PluginNoticeType.tierUp || PluginNoticeType.questDone => Colors.greenAccent,
      PluginNoticeType.eventFail || PluginNoticeType.tierDown => Colors.redAccent,
      PluginNoticeType.loveChanged => Colors.pinkAccent.shade100,
      _ => p.textMuted,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(PluginLabels.noticeIcon(notice.type), size: 13, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              PluginLabels.notice(l10n, notice, (name) => lookup(name).name),
              textAlign: TextAlign.center,
              style: TextStyle(color: p.textMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// AI가 엔딩을 제안했을 때 마지막 턴 아래에 붙는 카드.
class EndingSuggestCard extends StatelessWidget {
  const EndingSuggestCard({super.key, required this.onView, required this.onContinue});

  final VoidCallback onView;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    const gold = Color(0xFFE8C27A);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF15120C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          const Icon(Icons.auto_stories_outlined, color: gold, size: 22),
          const SizedBox(height: 6),
          Text(l10n.pluginEndingSuggestTitle,
              style: const TextStyle(color: gold, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            l10n.pluginEndingSuggestBody,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFBFB49C), fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onContinue,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: p.textSecondary,
                    side: BorderSide(color: p.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(l10n.pluginEndingSuggestContinue),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: onView,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: const Color(0xFF2A2010),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(l10n.pluginEndingSuggestView, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 입력창 왼쪽 '+' 버튼의 플러그인 메뉴 항목.
class PluginMenuEntry {
  const PluginMenuEntry({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

Future<void> showPluginMenuSheet(BuildContext context, List<PluginMenuEntry> entries) {
  final p = PaletteScope.of(context);
  final l10n = AppLocalizations.of(context)!;
  return showModalBottomSheet(
    context: context,
    backgroundColor: p.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.pluginMenuTitle, style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final entry in entries)
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      entry.onTap();
                    },
                    child: Container(
                      width: 92,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(14)),
                      child: Column(
                        children: [
                          Icon(entry.icon, color: p.textPrimary, size: 24),
                          const SizedBox(height: 6),
                          Text(entry.label,
                              textAlign: TextAlign.center, style: TextStyle(color: p.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// 퀘스트 목록 시트(진행 중/완료 탭). 진행 중인 퀘스트는 ✕로 지울 수 있다.
Future<void> showQuestSheet(
  BuildContext context, {
  required Stream<PluginState> states,
  required PluginState initial,
  required ValueChanged<QuestItem> onRemove,
}) {
  final p = PaletteScope.of(context);
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: p.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (sheetContext) => SafeArea(
      child: SizedBox(
        height: MediaQuery.of(sheetContext).size.height * 0.6,
        child: StreamBuilder<PluginState>(
          stream: states,
          initialData: initial,
          builder: (context, snapshot) => _QuestSheetBody(state: snapshot.data ?? initial, onRemove: onRemove),
        ),
      ),
    ),
  );
}

class _QuestSheetBody extends StatelessWidget {
  const _QuestSheetBody({required this.state, required this.onRemove});

  final PluginState state;
  final ValueChanged<QuestItem> onRemove;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    final active = state.activeQuests.reversed.toList();
    final done = state.doneQuests.reversed.toList();

    Widget list(List<QuestItem> quests, {required bool isDone}) {
      if (quests.isEmpty) {
        return Center(
          child: Text(isDone ? l10n.pluginQuestEmptyDone : l10n.pluginQuestEmptyActive,
              style: TextStyle(color: p.textFaint, fontSize: 13)),
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
        itemCount: quests.length,
        separatorBuilder: (_, _) => const SizedBox(height: 4),
        itemBuilder: (context, i) {
          final quest = quests[i];
          return Row(
            children: [
              Icon(
                isDone ? Icons.check_box : Icons.check_box_outline_blank,
                color: isDone ? p.primary : p.textMuted,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  quest.title,
                  style: TextStyle(
                    color: isDone ? p.textFaint : p.textPrimary,
                    fontSize: 14,
                    decoration: isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              if (!isDone)
                IconButton(
                  icon: Icon(Icons.close, color: p.textMuted, size: 18),
                  onPressed: () => onRemove(quest),
                )
              else
                const SizedBox(height: 40),
            ],
          );
        },
      );
    }

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const SizedBox(height: 14),
          Text(l10n.pluginQuestTitle, style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: p.background, borderRadius: BorderRadius.circular(10)),
            child: TabBar(
              indicator: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(10)),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: p.textPrimary,
              unselectedLabelColor: p.textFaint,
              tabs: [Tab(text: l10n.pluginQuestTabActive), Tab(text: l10n.pluginQuestTabDone)],
            ),
          ),
          Expanded(
            child: TabBarView(children: [list(active, isDone: false), list(done, isDone: true)]),
          ),
        ],
      ),
    );
  }
}

/// 티어 리스트 시트. 높은 티어부터 인물 아바타를 나열한다.
Future<void> showTierListSheet(BuildContext context, {required TierListState? tierList, required PluginMemberLookup lookup}) {
  final l10n = AppLocalizations.of(context)!;
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF120E1C),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (sheetContext) {
      final configured = tierList != null && tierList.isConfigured;
      const accent = Color(0xFF9B7BFF);
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.85),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                    Expanded(
                      child: Text(
                        configured && tierList.title.trim().isNotEmpty ? tierList.title.trim() : l10n.pluginTierListTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              if (!configured)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(l10n.pluginTierListEmpty, style: const TextStyle(color: Colors.white54)),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      for (final tier in tierList.tiers) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            children: [
                              Expanded(child: Divider(color: accent.withValues(alpha: 0.3))),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: Text('◆ $tier ◆',
                                    style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)),
                              ),
                              Expanded(child: Divider(color: accent.withValues(alpha: 0.3))),
                            ],
                          ),
                        ),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 14,
                          runSpacing: 12,
                          children: [
                            for (final entry in tierList.placements.entries.where((e) => e.value == tier))
                              _TierMember(member: lookup(entry.key), accent: accent),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _TierMember extends StatelessWidget {
  const _TierMember({required this.member, required this.accent});

  final PluginMember member;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accent.withValues(alpha: 0.7), width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: SizedBox(
                width: 64,
                height: 64,
                child: FittedBox(fit: BoxFit.cover, child: LocalAvatar(imagePath: member.imagePath, radius: 32)),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(member.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
        ],
      ),
    );
  }
}

/// 러브라인 시트. 쌍마다 두 아바타를 하트로 잇고 관계와 호감도를 보여준다.
Future<void> showLovelineSheet(BuildContext context, {required List<LovePair> love, required PluginMemberLookup lookup}) {
  final l10n = AppLocalizations.of(context)!;
  const pink = Color(0xFFFF8FC8);
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF140A22),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.85),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(colors: [Color(0xFF3B1E73), Color(0xFF6A2A8C), Color(0xFF2A1752)]),
              ),
              child: Column(
                children: [
                  Text('✦ ${l10n.pluginLovelineBanner} ✦', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(l10n.pluginLovelineTitle,
                      style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (love.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.pluginLovelineEmpty, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54)),
              ),
            for (final pair in love)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: pink.withValues(alpha: 0.25)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _LoveMember(member: lookup(pair.a))),
                        Column(
                          children: [
                            Icon(pair.score >= 50 ? Icons.favorite : Icons.heart_broken_outlined, color: pink, size: 26),
                            const SizedBox(height: 2),
                            Text('${pair.score}', style: const TextStyle(color: pink, fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Expanded(child: _LoveMember(member: lookup(pair.b))),
                      ],
                    ),
                    if (pair.relation.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(pair.relation.trim(),
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    ],
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: pair.score / 100,
                        minHeight: 5,
                        color: pink,
                        backgroundColor: Colors.white12,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _LoveMember extends StatelessWidget {
  const _LoveMember({required this.member});

  final PluginMember member;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LocalAvatar(imagePath: member.imagePath, radius: 24),
        const SizedBox(height: 6),
        Text(member.name,
            maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}

/// 엔딩 시트: '이야기 마무리하기' + 엔딩 모음.
Future<void> showEndingSheet(
  BuildContext context, {
  required int plotId,
  required String plotTitle,
  required Future<bool> Function() onFinishStory,
  bool autoStart = false,
}) {
  final p = PaletteScope.of(context);
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF0E0D12),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (sheetContext) => SafeArea(
      child: SizedBox(
        height: MediaQuery.of(sheetContext).size.height * 0.8,
        child: _EndingSheetBody(
          plotId: plotId,
          plotTitle: plotTitle,
          onFinishStory: onFinishStory,
          palettePrimary: p.primary,
          autoStart: autoStart,
        ),
      ),
    ),
  );
}

class _EndingSheetBody extends StatefulWidget {
  const _EndingSheetBody({
    required this.plotId,
    required this.plotTitle,
    required this.onFinishStory,
    required this.palettePrimary,
    this.autoStart = false,
  });

  final int plotId;
  final String plotTitle;

  /// 엔딩을 만들고 카드까지 보여준 뒤, 시트도 닫아야 하면 true를 돌려준다.
  final Future<bool> Function() onFinishStory;
  final Color palettePrimary;

  /// 엔딩 제안 카드의 '엔딩 보기'로 열었으면 곧바로 '이야기 마무리하기'를 시작한다.
  final bool autoStart;

  @override
  State<_EndingSheetBody> createState() => _EndingSheetBodyState();
}

class _EndingSheetBodyState extends State<_EndingSheetBody> {
  final _repository = PlotEndingRepository(AppDatabase.instance);
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoStart) WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
  }

  Future<void> _finish() async {
    if (_generating) return;
    setState(() => _generating = true);
    var close = false;
    try {
      close = await widget.onFinishStory();
    } finally {
      if (mounted) setState(() => _generating = false);
    }
    if (close && mounted) Navigator.of(context).pop();
  }

  Future<void> _confirmDelete(PlotEnding ending) async {
    final l10n = AppLocalizations.of(context)!;
    final p = PaletteScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: p.surface,
        content: Text(l10n.pluginEndingDeleteConfirm, style: TextStyle(color: p.textPrimary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel, style: TextStyle(color: p.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonDelete, style: TextStyle(color: p.danger)),
          ),
        ],
      ),
    );
    if (ok == true) await _repository.delete(ending.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
          child: Row(
            children: [
              IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.of(context).pop()),
              Text(l10n.pluginEndingTitle, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _generating ? null : _finish,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.palettePrimary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: widget.palettePrimary.withValues(alpha: 0.4),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: _generating
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                        const SizedBox(width: 10),
                        Text(l10n.pluginEndingGenerating),
                      ],
                    )
                  : Text(l10n.pluginEndingFinishButton, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<PlotEnding>>(
            stream: _repository.watchByPlot(widget.plotId),
            builder: (context, snapshot) {
              final endings = snapshot.data ?? const [];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Text(l10n.pluginEndingCollection, style: const TextStyle(color: Colors.white, fontSize: 14)),
                        const Spacer(),
                        Text(l10n.pluginEndingCollectionCount(endings.length),
                            style: const TextStyle(color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: endings.isEmpty
                        ? Center(
                            child: Text(l10n.pluginEndingCollectionEmpty, style: const TextStyle(color: Colors.white38)),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            itemCount: endings.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (context, i) => _EndingTile(
                              ending: endings[i],
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => EndingCardScreen(ending: endings[i], plotTitle: widget.plotTitle),
                                ),
                              ),
                              onLongPress: () => _confirmDelete(endings[i]),
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

Color endingToneColor(String tone) {
  switch (tone) {
    case 'bad':
      return const Color(0xFFE5534B);
    case 'happy':
      return const Color(0xFFF2C46D);
    default:
      return const Color(0xFFD9CBB0);
  }
}

class _EndingTile extends StatelessWidget {
  const _EndingTile({required this.ending, required this.onTap, required this.onLongPress});

  final PlotEnding ending;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final d = ending.createdAt;
    String two(int v) => v.toString().padLeft(2, '0');
    final date = '${two(d.year % 100)}. ${two(d.month)}. ${two(d.day)}. ${two(d.hour)}:${two(d.minute)}';
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      onLongPress: onLongPress,
      onSecondaryTap: onLongPress,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: const Color(0xFF17161C),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    ending.title,
                    style: TextStyle(color: endingToneColor(ending.tone), fontSize: 16, fontFamily: 'serif'),
                  ),
                ),
                Text(date, style: const TextStyle(color: Colors.white38, fontSize: 11)),
              ],
            ),
            if (ending.summary.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(ending.summary,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 12.5)),
            ],
          ],
        ),
      ),
    );
  }
}

/// [EndingCardScreen]이 돌려주는 '이어하기' 선택.
enum EndingContinueChoice { afterEpilogue, beforeEnding }

/// 엔딩 카드(제목/요약) → 탭하면 에필로그. [showContinueOptions]면 방금 만든 엔딩이라 아래에
/// '이어하기' 선택지를 함께 보여준다.
class EndingCardScreen extends StatefulWidget {
  const EndingCardScreen({
    super.key,
    required this.ending,
    required this.plotTitle,
    this.showContinueOptions = false,
  });

  final PlotEnding ending;
  final String plotTitle;
  final bool showContinueOptions;

  @override
  State<EndingCardScreen> createState() => _EndingCardScreenState();
}

class _EndingCardScreenState extends State<EndingCardScreen> {
  bool _showEpilogue = false;
  static const _gold = Color(0xFFE8C27A);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ending = widget.ending;
    final toneColor = endingToneColor(ending.tone);
    return Scaffold(
      backgroundColor: const Color(0xFF0B0A0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0A0E),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.of(context).pop()),
        title: Text(_showEpilogue ? l10n.pluginEpilogueTitle : l10n.pluginEndingTitle,
            style: const TextStyle(color: Colors.white, fontSize: 17)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: GestureDetector(
                  onTap: () => setState(() => _showEpilogue = !_showEpilogue),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: const RadialGradient(
                        colors: [Color(0xFF2A2316), Color(0xFF0E0C09)],
                        radius: 1.1,
                        center: Alignment(0, -0.6),
                      ),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _gold.withValues(alpha: 0.55)),
                    ),
                    padding: const EdgeInsets.all(6),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: _gold.withValues(alpha: 0.25)),
                      ),
                      child: _showEpilogue ? _buildEpilogue(ending) : _buildCard(l10n, ending, toneColor),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.showContinueOptions) _buildContinuePanel(l10n),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(
        width: 60,
        height: 1,
        margin: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.transparent, _gold.withValues(alpha: 0.8), Colors.transparent]),
        ),
      );

  Widget _buildCard(AppLocalizations l10n, PlotEnding ending, Color toneColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        children: [
          const Spacer(flex: 2),
          Text(widget.plotTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 13, letterSpacing: 2, fontFamily: 'serif')),
          const SizedBox(height: 16),
          Text(
            ending.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: toneColor,
              fontSize: 28,
              fontWeight: FontWeight.w600,
              fontFamily: 'serif',
              shadows: [Shadow(color: toneColor.withValues(alpha: 0.5), blurRadius: 18)],
            ),
          ),
          _divider(),
          if (ending.summary.isNotEmpty)
            Text(
              ending.summary,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.7, fontFamily: 'serif'),
            ),
          _divider(),
          const Spacer(flex: 3),
          Text(l10n.pluginEndingTapToRead, style: const TextStyle(color: Colors.white38, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildEpilogue(PlotEnding ending) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(ending.title,
                style: TextStyle(color: endingToneColor(ending.tone), fontSize: 18, fontFamily: 'serif')),
          ),
          const SizedBox(height: 18),
          Text(
            ending.epilogue,
            style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.8, fontFamily: 'serif'),
          ),
        ],
      ),
    );
  }

  Widget _buildContinuePanel(AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(color: const Color(0xFF1A1920), borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          Text(l10n.pluginEndingContinueTitle,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(l10n.pluginEndingContinueDescription, style: const TextStyle(color: Colors.white60, fontSize: 13)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(EndingContinueChoice.afterEpilogue),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3A3940),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(l10n.pluginEndingAfterEpilogue),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(EndingContinueChoice.beforeEnding),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PaletteScope.of(context).primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(l10n.pluginEndingBeforeEnding),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
