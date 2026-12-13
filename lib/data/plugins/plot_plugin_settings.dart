import 'dart:convert';

/// 주사위 이벤트가 얼마나 자주 등장할지.
enum DiceFrequency {
  /// 행동의 결과가 조금이라도 불확실하면 자주 굴린다.
  frequent,

  /// 스토리의 핵심 분기점이나 위기 상황에만 굴린다.
  critical,
}

/// 주사위 판정 카드의 테마(색감/장식). 실제 판정 규칙은 테마와 무관하게 같다.
enum DiceTheme { basic, schoolDesk, space, occult, pancakeButter, romanticRose }

/// 돌발 이벤트의 발동 상황은 최대 이만큼만 적을 수 있다.
const int suddenEventMaxTriggers = 5;

/// 플롯 편집 > 플러그인 탭에서 정하는 플롯 단위 플러그인 설정. [Plot.pluginSettings]에 JSON으로
/// 저장된다. 알 수 없는 키는 무시하고, 빠진 키는 기본값(꺼짐)으로 채워서 예전 데이터나
/// 다른 버전에서 만든 데이터도 안전하게 읽는다.
class PlotPluginSettings {
  const PlotPluginSettings({
    this.suddenEventEnabled = false,
    this.suddenEventTriggers = const [],
    this.endingEnabled = false,
    this.diceEnabled = false,
    this.diceFrequency = DiceFrequency.critical,
    this.diceTheme = DiceTheme.basic,
    this.questEnabled = false,
    this.clockEnabled = false,
    this.clockShowYear = true,
    this.clockShowMonthDay = true,
    this.clockShowWeekday = true,
    this.clockShowTime = true,
    this.tierListEnabled = false,
    this.lovelineEnabled = false,
  });

  // 전개 이벤트
  final bool suddenEventEnabled;

  /// 이벤트가 시작될 상황(선택). 비어 있으면 AI가 극적인 순간을 골라 드물게 시작한다.
  final List<String> suddenEventTriggers;
  final bool endingEnabled;
  final bool diceEnabled;
  final DiceFrequency diceFrequency;
  final DiceTheme diceTheme;
  final bool questEnabled;

  // 배경 설정
  final bool clockEnabled;
  final bool clockShowYear;
  final bool clockShowMonthDay;
  final bool clockShowWeekday;
  final bool clockShowTime;
  final bool tierListEnabled;
  final bool lovelineEnabled;

  /// 하나라도 켜져 있는지. 꺼져 있으면 채팅에 플러그인 관련 UI/지침을 전혀 붙이지 않는다.
  bool get anyEnabled =>
      suddenEventEnabled ||
      endingEnabled ||
      diceEnabled ||
      questEnabled ||
      clockEnabled ||
      tierListEnabled ||
      lovelineEnabled;

  PlotPluginSettings copyWith({
    bool? suddenEventEnabled,
    List<String>? suddenEventTriggers,
    bool? endingEnabled,
    bool? diceEnabled,
    DiceFrequency? diceFrequency,
    DiceTheme? diceTheme,
    bool? questEnabled,
    bool? clockEnabled,
    bool? clockShowYear,
    bool? clockShowMonthDay,
    bool? clockShowWeekday,
    bool? clockShowTime,
    bool? tierListEnabled,
    bool? lovelineEnabled,
  }) {
    return PlotPluginSettings(
      suddenEventEnabled: suddenEventEnabled ?? this.suddenEventEnabled,
      suddenEventTriggers: suddenEventTriggers ?? this.suddenEventTriggers,
      endingEnabled: endingEnabled ?? this.endingEnabled,
      diceEnabled: diceEnabled ?? this.diceEnabled,
      diceFrequency: diceFrequency ?? this.diceFrequency,
      diceTheme: diceTheme ?? this.diceTheme,
      questEnabled: questEnabled ?? this.questEnabled,
      clockEnabled: clockEnabled ?? this.clockEnabled,
      clockShowYear: clockShowYear ?? this.clockShowYear,
      clockShowMonthDay: clockShowMonthDay ?? this.clockShowMonthDay,
      clockShowWeekday: clockShowWeekday ?? this.clockShowWeekday,
      clockShowTime: clockShowTime ?? this.clockShowTime,
      tierListEnabled: tierListEnabled ?? this.tierListEnabled,
      lovelineEnabled: lovelineEnabled ?? this.lovelineEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'suddenEvent': {
          'enabled': suddenEventEnabled,
          'triggers': suddenEventTriggers,
        },
        'ending': {'enabled': endingEnabled},
        'dice': {
          'enabled': diceEnabled,
          'frequency': diceFrequency.name,
          'theme': diceTheme.name,
        },
        'quest': {'enabled': questEnabled},
        'clock': {
          'enabled': clockEnabled,
          'showYear': clockShowYear,
          'showMonthDay': clockShowMonthDay,
          'showWeekday': clockShowWeekday,
          'showTime': clockShowTime,
        },
        'tierList': {'enabled': tierListEnabled},
        'loveline': {'enabled': lovelineEnabled},
      };

  String toJsonString() => jsonEncode(toJson());

  static PlotPluginSettings fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const PlotPluginSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return fromJson(decoded);
    } catch (_) {
      // 손상된 값이면 전부 꺼진 상태로 취급한다.
    }
    return const PlotPluginSettings();
  }

  static PlotPluginSettings fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> section(String key) {
      final value = json[key];
      return value is Map<String, dynamic> ? value : const {};
    }

    bool flag(Map<String, dynamic> map, String key, bool fallback) {
      final value = map[key];
      return value is bool ? value : fallback;
    }

    T byName<T extends Enum>(List<T> values, Object? name, T fallback) {
      for (final v in values) {
        if (v.name == name) return v;
      }
      return fallback;
    }

    final sudden = section('suddenEvent');
    final dice = section('dice');
    final clock = section('clock');
    final triggers = (sudden['triggers'] as List?)
            ?.map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .take(suddenEventMaxTriggers)
            .toList() ??
        const <String>[];

    return PlotPluginSettings(
      suddenEventEnabled: flag(sudden, 'enabled', false),
      suddenEventTriggers: triggers,
      endingEnabled: flag(section('ending'), 'enabled', false),
      diceEnabled: flag(dice, 'enabled', false),
      diceFrequency: byName(DiceFrequency.values, dice['frequency'], DiceFrequency.critical),
      diceTheme: byName(DiceTheme.values, dice['theme'], DiceTheme.basic),
      questEnabled: flag(section('quest'), 'enabled', false),
      clockEnabled: flag(clock, 'enabled', false),
      clockShowYear: flag(clock, 'showYear', true),
      clockShowMonthDay: flag(clock, 'showMonthDay', true),
      clockShowWeekday: flag(clock, 'showWeekday', true),
      clockShowTime: flag(clock, 'showTime', true),
      tierListEnabled: flag(section('tierList'), 'enabled', false),
      lovelineEnabled: flag(section('loveline'), 'enabled', false),
    );
  }
}
