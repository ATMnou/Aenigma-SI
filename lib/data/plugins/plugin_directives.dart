import 'plot_plugin_settings.dart';
import 'plugin_state.dart';

/// AI 응답에서 뽑아낸 플러그인 태그 하나. [kind]는 대문자 태그 이름(TIME, QUEST, ...)이다.
class PluginDirective {
  const PluginDirective(this.kind, this.attrs, {this.positional = ''});

  final String kind;
  final Map<String, String> attrs;

  /// 속성 형식이 아닌 본문(예: `[TIME 2026-01-01 09:00]`의 날짜 부분).
  final String positional;

  String? attr(String key) {
    final value = attrs[key]?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  int? intAttr(String key) {
    final raw = attr(key);
    if (raw == null) return null;
    return int.tryParse(raw.replaceAll(RegExp(r'[^0-9\-]'), ''));
  }
}

class PluginParseResult {
  const PluginParseResult({required this.cleanText, required this.directives});

  /// 태그를 모두 걷어낸 본문. 그대로 [MessageFormatParser]에 넘기면 된다.
  final String cleanText;
  final List<PluginDirective> directives;
}

/// 스토리챗 플러그인의 AI 응답 태그를 다룬다.
///
/// 태그는 대괄호 한 쌍으로 된 한 줄짜리 지시문이고, 대화 로그(말풍선)에는 남기지 않는다:
/// - `[TIME 2026-01-01 09:30]` 달력·시계의 새 시각
/// - `[QUEST add="..."]` / `[QUEST done="..."]` 퀘스트 추가/완료
/// - `[TIER name="..." tier="..."]` 티어 이동
/// - `[LOVE a="..." b="..." relation="..." score=60]` 러브라인 갱신
/// - `[EVENT gauge="..." char="..." goal="..." value=65 target=20 dir=down turns=3]` 돌발 이벤트 시작
/// - `[GAUGE value=72 reason="..."]` 돌발 이벤트 게이지 변화
/// - `[DICE goal="..." target=14 bonus=2 reason="..."]` 주사위 판정 요청
/// - `[ENDING]` 엔딩 제안
class PluginDirectiveParser {
  static const _kinds = 'TIME|QUEST|TIER|LOVE|EVENT|GAUGE|DICE|ENDING';
  static final _tagPattern = RegExp('\\[($_kinds)\\b([^\\]\\n]*)\\]', caseSensitive: false);

  /// 스트리밍 중 아직 닫히지 않은 마지막 태그(예: `[QUEST add="길드`)를 미리보기에서 감춘다.
  static final _danglingTagPattern = RegExp('\\[($_kinds)\\b[^\\]\\n]*\$', caseSensitive: false);
  static final _attrPattern = RegExp(r'''(\w+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"']+))''');

  static PluginParseResult parse(String rawText) {
    final normalized = _normalizeQuotes(rawText);
    final directives = <PluginDirective>[];
    for (final match in _tagPattern.allMatches(normalized)) {
      final kind = match.group(1)!.toUpperCase();
      final body = match.group(2) ?? '';
      final attrs = <String, String>{};
      for (final m in _attrPattern.allMatches(body)) {
        attrs[m.group(1)!.toLowerCase()] = m.group(2) ?? m.group(3) ?? m.group(4) ?? '';
      }
      final positional = body.replaceAll(_attrPattern, '').trim();
      directives.add(PluginDirective(kind, attrs, positional: positional));
    }
    return PluginParseResult(cleanText: _strip(normalized, _tagPattern), directives: directives);
  }

  /// 스트리밍 미리보기용. 완성된 태그와 아직 닫히지 않은 태그를 모두 감춘다.
  static String stripForPreview(String rawText) {
    final withoutTags = _strip(_normalizeQuotes(rawText), _tagPattern);
    return withoutTags.replaceAll(_danglingTagPattern, '').trimRight();
  }

  static String _strip(String text, RegExp pattern) {
    final removed = text.replaceAll(pattern, '');
    // 태그만 있던 줄은 통째로 지우고, 그로 인해 생긴 3줄 이상의 빈 줄은 하나로 합친다.
    final lines = removed.split('\n').map((l) => l.trimRight()).toList();
    return lines.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  }

  static String _normalizeQuotes(String text) =>
      text.replaceAll(RegExp('[“”„‟]'), '"').replaceAll(RegExp('[‘’]'), "'");
}

/// 직전 상태 + 이번 응답의 태그 → 이번 턴이 끝난 뒤의 상태를 계산한다.
class PluginEngine {
  /// [isNewTurn]이 true면 플레이어 메시지에 대한 새 응답이라 돌발 이벤트의 남은 턴을 하나
  /// 소모한다. '이어쓰기'처럼 같은 턴을 늘리는 경우는 false로, 시각/퀘스트/티어/러브라인만
  /// 반영하고 이벤트·주사위·엔딩 판정은 건드리지 않는다.
  static PluginState apply({
    required PluginState previous,
    required List<PluginDirective> directives,
    required PlotPluginSettings settings,
    required bool isNewTurn,
  }) {
    var state = isNewTurn ? previous.carriedForward() : previous;
    final notices = <PluginNotice>[...(isNewTurn ? const <PluginNotice>[] : previous.notices)];

    // 돌발 이벤트: 이미 진행 중이면 이번 턴의 게이지 변화를 반영하고 판정한다.
    if (isNewTurn && settings.suddenEventEnabled && state.event != null && state.event!.isActive) {
      var event = state.event!;
      final gauge = directives.lastWhereOrNull((d) => d.kind == 'GAUGE');
      event = event.copyWith(
        value: gauge?.intAttr('value') ?? event.value,
        reason: gauge?.attr('reason') ?? '',
        turnsLeft: event.turnsLeft - 1,
      );
      if (event.reachedTarget) {
        event = event.copyWith(status: SuddenEventStatus.success);
        notices.add(PluginNotice(PluginNoticeType.eventSuccess, [event.goal]));
      } else if (event.hitFailEdge || event.turnsLeft <= 0) {
        event = event.copyWith(status: SuddenEventStatus.fail);
        notices.add(PluginNotice(PluginNoticeType.eventFail, [event.goal]));
      }
      state = state.copyWith(event: event);
    }

    for (final d in directives) {
      switch (d.kind) {
        case 'TIME':
          if (!settings.clockEnabled) break;
          final time = _parseTime(d, state.clock ?? defaultPluginClock);
          if (time != null) state = state.copyWith(clock: time);
        case 'QUEST':
          if (!settings.questEnabled) break;
          state = _applyQuest(state, d, notices);
        case 'TIER':
          if (!settings.tierListEnabled) break;
          state = _applyTier(state, d, notices);
        case 'LOVE':
          if (!settings.lovelineEnabled) break;
          state = _applyLove(state, d, notices);
        case 'EVENT':
          if (!isNewTurn || !settings.suddenEventEnabled) break;
          if (state.event != null && state.event!.isActive) break;
          final event = _startEvent(d);
          if (event != null) {
            state = state.copyWith(event: event);
            notices.add(PluginNotice(PluginNoticeType.eventStart, [event.goal]));
          }
        case 'DICE':
          if (!isNewTurn || !settings.diceEnabled || state.dice != null) break;
          final goal = d.attr('goal');
          if (goal == null) break;
          state = state.copyWith(
            dice: DiceRequestState(
              goal: goal,
              target: (d.intAttr('target') ?? 12).clamp(2, 30),
              bonus: (d.intAttr('bonus') ?? 0).clamp(-10, 10),
              bonusReason: d.attr('reason') ?? '',
            ),
          );
        case 'ENDING':
          if (!isNewTurn || !settings.endingEnabled) break;
          state = state.copyWith(endingSuggested: true);
      }
    }
    return state.copyWith(notices: notices);
  }

  static final _datePattern = RegExp(r'(-?\d{1,4})[-./년]\s*(\d{1,2})[-./월]\s*(\d{1,2})');
  static final _timePattern = RegExp(r'(\d{1,2})\s*[:시]\s*(\d{1,2})?');

  /// `2026-01-01 09:30`, `1516년 4월 25일 11:15`, `09:30`(날짜 생략 = 같은 날) 등을 받는다.
  static DateTime? _parseTime(PluginDirective d, DateTime current) {
    final raw = [d.positional, d.attr('date') ?? '', d.attr('time') ?? '', d.attr('value') ?? ''].join(' ');
    final date = _datePattern.firstMatch(raw);
    final rest = date == null ? raw : raw.substring(date.end);
    final time = _timePattern.firstMatch(rest);
    if (date == null && time == null) return null;
    final year = date == null ? current.year : int.parse(date.group(1)!);
    final month = date == null ? current.month : int.parse(date.group(2)!);
    final day = date == null ? current.day : int.parse(date.group(3)!);
    final hour = time == null ? current.hour : int.parse(time.group(1)!);
    final minute = time == null ? current.minute : int.tryParse(time.group(2) ?? '') ?? 0;
    if (month < 1 || month > 12 || day < 1 || day > 31 || hour > 24 || minute > 59) return null;
    return DateTime(year, month, day, hour, minute);
  }

  static PluginState _applyQuest(PluginState state, PluginDirective d, List<PluginNotice> notices) {
    final quests = [...state.quests];
    final added = d.attr('add') ?? d.attr('new');
    final done = d.attr('done') ?? d.attr('complete');
    final removed = d.attr('remove') ?? d.attr('fail');
    if (added != null && !quests.any((q) => pluginNamesMatch(q.title, added))) {
      quests.add(QuestItem(title: added));
      notices.add(PluginNotice(PluginNoticeType.questAdded, [added]));
    }
    if (done != null) {
      final index = _findQuest(quests, done);
      if (index != -1 && !quests[index].done) {
        quests[index] = quests[index].copyWith(done: true);
        notices.add(PluginNotice(PluginNoticeType.questDone, [quests[index].title]));
      }
    }
    if (removed != null) {
      final index = _findQuest(quests, removed);
      if (index != -1 && !quests[index].done) quests.removeAt(index);
    }
    return state.copyWith(quests: quests);
  }

  /// 정확히 같은 제목을 먼저 찾고, 없으면 이모지/수식어가 붙어 있어도 서로 포함 관계면 같은 퀘스트로 본다.
  static int _findQuest(List<QuestItem> quests, String title) {
    final exact = quests.indexWhere((q) => pluginNamesMatch(q.title, title));
    if (exact != -1) return exact;
    final needle = normalizePluginName(title);
    return quests.indexWhere((q) {
      final hay = normalizePluginName(q.title);
      return hay.contains(needle) || needle.contains(hay);
    });
  }

  static PluginState _applyTier(PluginState state, PluginDirective d, List<PluginNotice> notices) {
    final tierList = state.tierList;
    final name = d.attr('name') ?? d.attr('char');
    final rawTier = d.attr('tier');
    if (tierList == null || name == null || rawTier == null) return state;
    final tier = tierList.resolveTier(rawTier);
    if (tier == null) return state;
    final before = tierList.tierOf(name);
    if (before == tier) return state;
    final displayName = tierList.placements.keys.firstWhere((k) => pluginNamesMatch(k, name), orElse: () => name);
    if (before == null) {
      notices.add(PluginNotice(PluginNoticeType.tierPlaced, [displayName, tier]));
    } else {
      final up = tierList.tiers.indexOf(tier) < tierList.tiers.indexOf(before);
      notices.add(PluginNotice(up ? PluginNoticeType.tierUp : PluginNoticeType.tierDown, [displayName, before, tier]));
    }
    return state.copyWith(tierList: tierList.place(name, tier));
  }

  static PluginState _applyLove(PluginState state, PluginDirective d, List<PluginNotice> notices) {
    final a = d.attr('a');
    final b = d.attr('b');
    if (a == null || b == null || pluginNamesMatch(a, b)) return state;
    final love = [...state.love];
    final index = love.indexWhere((p) => p.connects(a, b));
    final relation = d.attr('relation');
    final score = d.intAttr('score');
    if (index == -1) {
      final pair = LovePair(a: a, b: b, relation: relation ?? '', score: (score ?? 50).clamp(0, 100));
      love.add(pair);
      notices.add(PluginNotice(PluginNoticeType.loveChanged, [a, b, '', pair.relation]));
    } else {
      final old = love[index];
      final updated = old.copyWith(relation: relation, score: score);
      if (updated.relation != old.relation) {
        notices.add(PluginNotice(PluginNoticeType.loveChanged, [old.a, old.b, old.relation, updated.relation]));
      }
      love[index] = updated;
    }
    return state.copyWith(love: love);
  }

  static SuddenEventState? _startEvent(PluginDirective d) {
    final goal = d.attr('goal');
    final gauge = d.attr('gauge') ?? d.attr('name');
    if (goal == null || gauge == null) return null;
    final value = (d.intAttr('value') ?? 50).clamp(0, 100);
    final target = (d.intAttr('target') ?? 50).clamp(0, 100);
    final rawDir = d.attr('dir') ?? d.attr('direction');
    final direction = rawDir == null ? (target <= value ? 'down' : 'up') : (rawDir.toLowerCase().startsWith('u') ? 'up' : 'down');
    final turns = (d.intAttr('turns') ?? 3).clamp(1, 10);
    final event = SuddenEventState(
      gauge: gauge,
      character: d.attr('char') ?? d.attr('character') ?? '',
      goal: goal,
      value: value,
      target: target,
      direction: direction,
      turnsLeft: turns,
      totalTurns: turns,
      reason: d.attr('reason') ?? '',
    );
    // 시작부터 이미 목표를 넘어서 있으면 이벤트가 성립하지 않는다.
    return event.reachedTarget || event.hitFailEdge ? null : event;
  }
}

extension _LastWhereOrNull<T> on List<T> {
  T? lastWhereOrNull(bool Function(T) test) {
    for (var i = length - 1; i >= 0; i--) {
      if (test(this[i])) return this[i];
    }
    return null;
  }
}
