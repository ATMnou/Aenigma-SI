import 'dart:convert';

/// 티어 리스트/러브라인에서 플레이어 자신을 가리키는 이름. 화면에 그릴 때 지금 대화 프로필
/// 이름으로 바꿔 보여주고, AI에게도 `{{user}}`로 지칭하라고 알려준다.
const String pluginUserToken = '{{user}}';

/// 달력·시계를 따로 정하지 않았을 때의 시작 시각.
final DateTime defaultPluginClock = DateTime(2026, 1, 1, 9, 0);

/// 이름 비교용 정규화(공백/대소문자 무시). AI가 이름 앞뒤에 공백을 붙이는 경우가 잦다.
String normalizePluginName(String name) => name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

bool pluginNamesMatch(String a, String b) => normalizePluginName(a) == normalizePluginName(b);

/// 퀘스트 한 건.
class QuestItem {
  const QuestItem({required this.title, this.done = false});

  final String title;
  final bool done;

  QuestItem copyWith({String? title, bool? done}) => QuestItem(title: title ?? this.title, done: done ?? this.done);

  Map<String, dynamic> toJson() => {'title': title, 'done': done};

  static QuestItem? fromJson(Object? json) {
    if (json is! Map) return null;
    final title = json['title']?.toString().trim() ?? '';
    if (title.isEmpty) return null;
    return QuestItem(title: title, done: json['done'] == true);
  }
}

/// 티어 리스트. [tiers]는 위(높은 티어)에서 아래 순서이고, [placements]는 인물 이름 → 티어 이름.
/// 인물 이름은 등록된 캐릭터 이름이거나 [pluginUserToken], 또는 AI가 즉석에서 등장시킨 인물이다.
class TierListState {
  const TierListState({
    this.title = '',
    this.criteria = '',
    this.tiers = const [],
    this.placements = const {},
  });

  final String title;

  /// 무엇을 기준으로 티어가 오르내리는지(AI에게 그대로 전달된다).
  final String criteria;
  final List<String> tiers;
  final Map<String, String> placements;

  bool get isConfigured => tiers.isNotEmpty;

  /// [member]가 지금 속한 티어(없으면 null). 이름은 느슨하게 비교한다.
  String? tierOf(String member) {
    for (final entry in placements.entries) {
      if (pluginNamesMatch(entry.key, member)) return entry.value;
    }
    return null;
  }

  /// 같은 이름(느슨한 비교)이 이미 있으면 그 키를 그대로 쓰고 티어만 바꾼다.
  TierListState place(String member, String tier) {
    final next = <String, String>{};
    var replaced = false;
    for (final entry in placements.entries) {
      if (!replaced && pluginNamesMatch(entry.key, member)) {
        next[entry.key] = tier;
        replaced = true;
      } else {
        next[entry.key] = entry.value;
      }
    }
    if (!replaced) next[member.trim()] = tier;
    return copyWith(placements: next);
  }

  /// [tier]에 해당하는 실제 티어 이름(대소문자/공백이 달라도 등록된 이름으로 맞춘다).
  String? resolveTier(String tier) {
    for (final t in tiers) {
      if (pluginNamesMatch(t, tier)) return t;
    }
    return null;
  }

  TierListState copyWith({
    String? title,
    String? criteria,
    List<String>? tiers,
    Map<String, String>? placements,
  }) {
    return TierListState(
      title: title ?? this.title,
      criteria: criteria ?? this.criteria,
      tiers: tiers ?? this.tiers,
      placements: placements ?? this.placements,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'criteria': criteria,
        'tiers': tiers,
        'placements': placements,
      };

  static TierListState? fromJson(Object? json) {
    if (json is! Map) return null;
    final tiers = (json['tiers'] as List?)?.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList() ??
        const <String>[];
    final placements = <String, String>{};
    final rawPlacements = json['placements'];
    if (rawPlacements is Map) {
      rawPlacements.forEach((key, value) {
        final member = key.toString().trim();
        final tier = value?.toString().trim() ?? '';
        if (member.isNotEmpty && tier.isNotEmpty) placements[member] = tier;
      });
    }
    return TierListState(
      title: json['title']?.toString() ?? '',
      criteria: json['criteria']?.toString() ?? '',
      tiers: tiers,
      placements: placements,
    );
  }
}

/// 러브라인 한 쌍. [score]는 0~100 사이의 호감/친밀도다.
class LovePair {
  const LovePair({required this.a, required this.b, this.relation = '', this.score = 50});

  final String a;
  final String b;
  final String relation;
  final int score;

  bool connects(String x, String y) =>
      (pluginNamesMatch(a, x) && pluginNamesMatch(b, y)) || (pluginNamesMatch(a, y) && pluginNamesMatch(b, x));

  LovePair copyWith({String? a, String? b, String? relation, int? score}) {
    return LovePair(
      a: a ?? this.a,
      b: b ?? this.b,
      relation: relation ?? this.relation,
      score: (score ?? this.score).clamp(0, 100),
    );
  }

  Map<String, dynamic> toJson() => {'a': a, 'b': b, 'relation': relation, 'score': score};

  static LovePair? fromJson(Object? json) {
    if (json is! Map) return null;
    final a = json['a']?.toString().trim() ?? '';
    final b = json['b']?.toString().trim() ?? '';
    if (a.isEmpty || b.isEmpty) return null;
    return LovePair(
      a: a,
      b: b,
      relation: json['relation']?.toString() ?? '',
      score: ((json['score'] as num?)?.round() ?? 50).clamp(0, 100),
    );
  }
}

enum SuddenEventStatus { active, success, fail }

/// 진행 중인(또는 방금 끝난) 돌발 이벤트. 게이지는 0~100이고, [direction]이 'down'이면
/// [value]가 [target] 이하로, 'up'이면 이상으로 만들어야 성공한다. 반대쪽 끝(0 또는 100)에
/// 닿으면 턴이 남아 있어도 곧바로 실패다.
class SuddenEventState {
  const SuddenEventState({
    required this.gauge,
    this.character = '',
    required this.goal,
    required this.value,
    required this.target,
    required this.direction,
    required this.turnsLeft,
    required this.totalTurns,
    this.status = SuddenEventStatus.active,
    this.reason = '',
  });

  /// 게이지 이름(예: 의심, 설득, 체력).
  final String gauge;

  /// 게이지의 주인(예: 윤서아). 없으면 빈 문자열.
  final String character;
  final String goal;
  final int value;
  final int target;

  /// 'down' 또는 'up'.
  final String direction;
  final int turnsLeft;
  final int totalTurns;
  final SuddenEventStatus status;

  /// 직전 턴에 게이지가 왜 움직였는지.
  final String reason;

  bool get isDown => direction == 'down';
  bool get isActive => status == SuddenEventStatus.active;
  bool get reachedTarget => isDown ? value <= target : value >= target;

  /// 실패 쪽 끝에 닿았는지.
  bool get hitFailEdge => isDown ? value >= 100 : value <= 0;

  SuddenEventState copyWith({
    int? value,
    int? turnsLeft,
    SuddenEventStatus? status,
    String? reason,
  }) {
    return SuddenEventState(
      gauge: gauge,
      character: character,
      goal: goal,
      value: (value ?? this.value).clamp(0, 100),
      target: target,
      direction: direction,
      turnsLeft: turnsLeft ?? this.turnsLeft,
      totalTurns: totalTurns,
      status: status ?? this.status,
      reason: reason ?? this.reason,
    );
  }

  Map<String, dynamic> toJson() => {
        'gauge': gauge,
        'character': character,
        'goal': goal,
        'value': value,
        'target': target,
        'direction': direction,
        'turnsLeft': turnsLeft,
        'totalTurns': totalTurns,
        'status': status.name,
        'reason': reason,
      };

  static SuddenEventState? fromJson(Object? json) {
    if (json is! Map) return null;
    final status = SuddenEventStatus.values.where((s) => s.name == json['status']);
    return SuddenEventState(
      gauge: json['gauge']?.toString() ?? '',
      character: json['character']?.toString() ?? '',
      goal: json['goal']?.toString() ?? '',
      value: ((json['value'] as num?)?.round() ?? 50).clamp(0, 100),
      target: ((json['target'] as num?)?.round() ?? 50).clamp(0, 100),
      direction: json['direction'] == 'up' ? 'up' : 'down',
      turnsLeft: (json['turnsLeft'] as num?)?.round() ?? 0,
      totalTurns: (json['totalTurns'] as num?)?.round() ?? 0,
      status: status.isEmpty ? SuddenEventStatus.active : status.first,
      reason: json['reason']?.toString() ?? '',
    );
  }
}

/// AI가 이번 턴에 요청한 주사위 판정. d20 + [bonus]가 [target] 이상이면 성공이고, 주사위 눈이
/// 20이면 대성공, 1이면 대실패다. [roll]은 플레이어가 굴린 뒤에 채워진다.
class DiceRequestState {
  const DiceRequestState({
    required this.goal,
    required this.target,
    this.bonus = 0,
    this.bonusReason = '',
    this.roll,
    this.rollCount = 0,
    this.resolved = false,
  });

  final String goal;
  final int target;
  final int bonus;
  final String bonusReason;
  final int? roll;

  /// 몇 번 굴렸는지(다시 굴리기 포함).
  final int rollCount;

  /// 결과를 받아들여 이야기를 이어갔는지. true면 더 굴릴 수 없다.
  final bool resolved;

  int? get total => roll == null ? null : roll! + bonus;

  DiceOutcome? get outcome {
    final r = roll;
    if (r == null) return null;
    if (r == 20) return DiceOutcome.criticalSuccess;
    if (r == 1) return DiceOutcome.criticalFailure;
    return r + bonus >= target ? DiceOutcome.success : DiceOutcome.failure;
  }

  DiceRequestState copyWith({int? roll, int? rollCount, bool? resolved}) {
    return DiceRequestState(
      goal: goal,
      target: target,
      bonus: bonus,
      bonusReason: bonusReason,
      roll: roll ?? this.roll,
      rollCount: rollCount ?? this.rollCount,
      resolved: resolved ?? this.resolved,
    );
  }

  Map<String, dynamic> toJson() => {
        'goal': goal,
        'target': target,
        'bonus': bonus,
        'bonusReason': bonusReason,
        'roll': roll,
        'rollCount': rollCount,
        'resolved': resolved,
      };

  static DiceRequestState? fromJson(Object? json) {
    if (json is! Map) return null;
    return DiceRequestState(
      goal: json['goal']?.toString() ?? '',
      target: ((json['target'] as num?)?.round() ?? 12).clamp(2, 30),
      bonus: (json['bonus'] as num?)?.round() ?? 0,
      bonusReason: json['bonusReason']?.toString() ?? '',
      roll: (json['roll'] as num?)?.round(),
      rollCount: (json['rollCount'] as num?)?.round() ?? 0,
      resolved: json['resolved'] == true,
    );
  }
}

enum DiceOutcome { criticalSuccess, success, failure, criticalFailure }

extension DiceOutcomeX on DiceOutcome {
  bool get isSuccess => this == DiceOutcome.criticalSuccess || this == DiceOutcome.success;
}

/// 턴 아래에 작게 보여주는 알림 한 줄의 종류.
enum PluginNoticeType {
  eventStart,
  eventSuccess,
  eventFail,
  tierUp,
  tierDown,
  tierPlaced,
  questAdded,
  questDone,
  loveChanged,
}

/// 턴 아래에 작게 보여주는 알림(돌발 이벤트 시작/결과, 티어 승급·강등, 퀘스트 추가·완료,
/// 러브라인 변화). 문구는 화면에서 [type]과 [args]로 지역화해 만든다.
class PluginNotice {
  const PluginNotice(this.type, [this.args = const []]);

  final PluginNoticeType type;
  final List<String> args;

  String arg(int i) => i < args.length ? args[i] : '';

  Map<String, dynamic> toJson() => {'type': type.name, 'args': args};

  static PluginNotice? fromJson(Object? json) {
    if (json is! Map) return null;
    final type = PluginNoticeType.values.where((t) => t.name == json['type']);
    if (type.isEmpty) return null;
    return PluginNotice(
      type.first,
      (json['args'] as List?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }
}

/// 한 턴(의 한 버전)이 끝난 시점의 플러그인 상태. [clock]/[quests]/[tierList]/[love]/[event]는
/// 다음 턴으로 이어지는 지속 상태이고, [dice]/[notices]/[endingSuggested]는 그 턴에만 속한다.
class PluginState {
  const PluginState({
    this.clock,
    this.quests = const [],
    this.tierList,
    this.love = const [],
    this.event,
    this.dice,
    this.notices = const [],
    this.endingSuggested = false,
    this.endingDismissed = false,
  });

  final DateTime? clock;
  final List<QuestItem> quests;
  final TierListState? tierList;
  final List<LovePair> love;
  final SuddenEventState? event;
  final DiceRequestState? dice;
  final List<PluginNotice> notices;

  /// AI가 이 턴에서 이야기가 결말에 다다랐다고 보고 엔딩을 제안했는지.
  final bool endingSuggested;

  /// 플레이어가 그 제안을 '계속하기'로 넘겼는지.
  final bool endingDismissed;

  List<QuestItem> get activeQuests => quests.where((q) => !q.done).toList();
  List<QuestItem> get doneQuests => quests.where((q) => q.done).toList();

  /// 다음 턴의 출발점. 턴 전용 값은 비우고, 이미 끝난 돌발 이벤트는 내려놓는다.
  PluginState carriedForward() => PluginState(
        clock: clock,
        quests: quests,
        tierList: tierList,
        love: love,
        event: event != null && event!.isActive ? event : null,
      );

  PluginState copyWith({
    DateTime? clock,
    List<QuestItem>? quests,
    TierListState? tierList,
    List<LovePair>? love,
    SuddenEventState? event,
    bool clearEvent = false,
    DiceRequestState? dice,
    bool clearDice = false,
    List<PluginNotice>? notices,
    bool? endingSuggested,
    bool? endingDismissed,
  }) {
    return PluginState(
      clock: clock ?? this.clock,
      quests: quests ?? this.quests,
      tierList: tierList ?? this.tierList,
      love: love ?? this.love,
      event: clearEvent ? null : (event ?? this.event),
      dice: clearDice ? null : (dice ?? this.dice),
      notices: notices ?? this.notices,
      endingSuggested: endingSuggested ?? this.endingSuggested,
      endingDismissed: endingDismissed ?? this.endingDismissed,
    );
  }

  Map<String, dynamic> toJson() => {
        if (clock != null) 'clock': clock!.toIso8601String(),
        'quests': quests.map((q) => q.toJson()).toList(),
        if (tierList != null) 'tierList': tierList!.toJson(),
        'love': love.map((l) => l.toJson()).toList(),
        if (event != null) 'event': event!.toJson(),
        if (dice != null) 'dice': dice!.toJson(),
        'notices': notices.map((n) => n.toJson()).toList(),
        'endingSuggested': endingSuggested,
        'endingDismissed': endingDismissed,
      };

  String toJsonString() => jsonEncode(toJson());

  static PluginState fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const PluginState();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return fromJson(decoded);
    } catch (_) {
      // 손상된 값이면 빈 상태로 취급한다.
    }
    return const PluginState();
  }

  static PluginState fromJson(Map json) {
    List<T> listOf<T>(Object? raw, T? Function(Object?) parse) =>
        (raw is List ? raw : const []).map(parse).whereType<T>().toList();

    return PluginState(
      clock: DateTime.tryParse(json['clock']?.toString() ?? ''),
      quests: listOf(json['quests'], QuestItem.fromJson),
      tierList: TierListState.fromJson(json['tierList']),
      love: listOf(json['love'], LovePair.fromJson),
      event: SuddenEventState.fromJson(json['event']),
      dice: DiceRequestState.fromJson(json['dice']),
      notices: listOf(json['notices'], PluginNotice.fromJson),
      endingSuggested: json['endingSuggested'] == true,
      endingDismissed: json['endingDismissed'] == true,
    );
  }
}

/// 플롯 편집 > 인트로 탭에서 인트로 버전마다 정하는 플러그인 초기 상태.
/// [IntroVersion.pluginInitialState]에 JSON으로 저장된다.
class IntroPluginSetup {
  const IntroPluginSetup({
    this.clock,
    this.quests = const [],
    this.tierList,
    this.love = const [],
  });

  final DateTime? clock;
  final List<String> quests;
  final TierListState? tierList;
  final List<LovePair> love;

  IntroPluginSetup copyWith({
    DateTime? clock,
    bool clearClock = false,
    List<String>? quests,
    TierListState? tierList,
    bool clearTierList = false,
    List<LovePair>? love,
  }) {
    return IntroPluginSetup(
      clock: clearClock ? null : (clock ?? this.clock),
      quests: quests ?? this.quests,
      tierList: clearTierList ? null : (tierList ?? this.tierList),
      love: love ?? this.love,
    );
  }

  /// 이 인트로로 시작한 대화의 첫 플러그인 상태.
  PluginState toInitialState() => PluginState(
        clock: clock ?? defaultPluginClock,
        quests: quests.map((q) => QuestItem(title: q)).toList(),
        tierList: tierList,
        love: love,
      );

  Map<String, dynamic> toJson() => {
        if (clock != null) 'clock': clock!.toIso8601String(),
        'quests': quests,
        if (tierList != null) 'tierList': tierList!.toJson(),
        'love': love.map((l) => l.toJson()).toList(),
      };

  String toJsonString() => jsonEncode(toJson());

  static IntroPluginSetup fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const IntroPluginSetup();
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return const IntroPluginSetup();
      return IntroPluginSetup(
        clock: DateTime.tryParse(json['clock']?.toString() ?? ''),
        quests: (json['quests'] as List?)?.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList() ??
            const [],
        tierList: TierListState.fromJson(json['tierList']),
        love: ((json['love'] as List?) ?? const []).map(LovePair.fromJson).whereType<LovePair>().toList(),
      );
    } catch (_) {
      return const IntroPluginSetup();
    }
  }
}
