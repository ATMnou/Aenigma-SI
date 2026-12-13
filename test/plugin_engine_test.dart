import 'package:flutter_test/flutter_test.dart';
import 'package:microzed/data/plugins/plot_plugin_settings.dart';
import 'package:microzed/data/plugins/plugin_directives.dart';
import 'package:microzed/data/plugins/plugin_state.dart';

void main() {
  const settings = PlotPluginSettings(
    suddenEventEnabled: true,
    endingEnabled: true,
    diceEnabled: true,
    questEnabled: true,
    clockEnabled: true,
    tierListEnabled: true,
    lovelineEnabled: true,
  );

  PluginState step(PluginState prev, String text, {bool newTurn = true}) {
    final parsed = PluginDirectiveParser.parse(text);
    return PluginEngine.apply(previous: prev, directives: parsed.directives, settings: settings, isNewTurn: newTurn);
  }

  test('tags are stripped from the visible text', () {
    final r = PluginDirectiveParser.parse('@나레이션: 비가 내린다.\n[TIME 2026-01-02 21:30]\n[QUEST add="열쇠 찾기"]');
    expect(r.cleanText.trim(), '@나레이션: 비가 내린다.');
    expect(r.directives.length, 2);
    expect(PluginDirectiveParser.stripForPreview('안녕 [QUEST add="열').trim(), '안녕');
  });

  test('clock, quests, tier, love', () {
    var s = const PluginState(
      tierList: TierListState(title: '서열', tiers: ['S', 'A', 'B'], placements: {'민준': 'B'}),
    );
    s = step(s, '[TIME 2026-01-02 21:30][QUEST add="열쇠 찾기"][TIER name="민준" tier="A"][LOVE a="민준" b="{{user}}" relation="썸" score=60]');
    expect(s.clock, DateTime(2026, 1, 2, 21, 30));
    expect(s.activeQuests.single.title, '열쇠 찾기');
    expect(s.tierList!.tierOf('민준'), 'A');
    expect(s.love.single.score, 60);
    expect(s.notices.map((n) => n.type), containsAll([PluginNoticeType.questAdded, PluginNoticeType.tierUp]));
    s = step(s.carriedForward(), '[QUEST done="열쇠 찾기"]');
    expect(s.activeQuests, isEmpty);
    expect(s.doneQuests.single.title, '열쇠 찾기');
  });

  test('sudden event succeeds when the gauge reaches the target', () {
    var s = step(const PluginState(), '[EVENT gauge="분노" char="민준" goal="달래기" value=80 target=30 turns=3]');
    expect(s.event!.isActive, isTrue);
    s = step(s.carriedForward(), '[GAUGE value=50 reason="사과했다"]');
    expect(s.event!.isActive, isTrue);
    expect(s.event!.turnsLeft, 2);
    s = step(s.carriedForward(), '[GAUGE value=25]');
    expect(s.event!.status, SuddenEventStatus.success);
  });

  test('sudden event fails when turns run out', () {
    var s = step(const PluginState(), '[EVENT gauge="의심" goal="의심 풀기" value=40 target=10 turns=1]');
    s = step(s.carriedForward(), '[GAUGE value=35]');
    expect(s.event!.status, SuddenEventStatus.fail);
  });

  test('dice and ending', () {
    final s = step(const PluginState(), '[DICE goal="담 넘기" target=14 bonus=2 reason="운동신경"][ENDING]');
    expect(s.dice!.target, 14);
    expect(s.dice!.bonus, 2);
    expect(s.endingSuggested, isTrue);
    final rolled = s.copyWith(dice: s.dice!.copyWith(roll: 12));
    expect(rolled.dice!.outcome, DiceOutcome.success);
    expect(s.carriedForward().dice, isNull);
  });
}
