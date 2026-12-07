import '../db/database.dart';
import 'lore_matcher.dart';

/// 로어북 항목의 제목/키워드/본문을 뺀 나머지 활성화 조건 묶음.
/// 편집 화면, SillyTavern/JanitorAI/`.mzplot` 가져오기, 저장이 모두 이 타입을 주고받는다.
class LoreEntryOptions {
  const LoreEntryOptions({
    this.enabled = true,
    this.isConstant = false,
    this.secondaryKeywords = '',
    this.selectiveLogic = LoreSelectiveLogic.andAny,
    this.caseSensitive = false,
    this.matchWholeWords = false,
    this.scanDepth,
    this.insertionOrder = defaultInsertionOrder,
  });

  static const defaultInsertionOrder = 100;

  final bool enabled;
  final bool isConstant;

  /// 콤마로 join한 보조 키워드.
  final String secondaryKeywords;
  final LoreSelectiveLogic selectiveLogic;
  final bool caseSensitive;
  final bool matchWholeWords;
  final int? scanDepth;
  final int insertionOrder;

  factory LoreEntryOptions.fromEntry(LorebookEntry e) => LoreEntryOptions(
        enabled: e.enabled,
        isConstant: e.isConstant,
        secondaryKeywords: e.secondaryKeywords,
        selectiveLogic: e.selectiveLogic,
        caseSensitive: e.caseSensitive,
        matchWholeWords: e.matchWholeWords,
        scanDepth: e.scanDepth,
        insertionOrder: e.insertionOrder,
      );

  /// `.mzplot`의 lorebookEntries 행([LorebookEntry.toJson]). 이 필드들이 생기기 전에
  /// 내보낸 파일에는 키가 없으므로 전부 기본값으로 채운다.
  factory LoreEntryOptions.fromAppJson(Map<String, dynamic> json) => LoreEntryOptions(
        enabled: json['enabled'] as bool? ?? true,
        isConstant: json['isConstant'] as bool? ?? false,
        secondaryKeywords: json['secondaryKeywords'] as String? ?? '',
        selectiveLogic: _logicFrom(json['selectiveLogic']),
        caseSensitive: json['caseSensitive'] as bool? ?? false,
        matchWholeWords: json['matchWholeWords'] as bool? ?? false,
        scanDepth: _intFrom(json['scanDepth']),
        insertionOrder: _intFrom(json['insertionOrder']) ?? defaultInsertionOrder,
      );

  /// SillyTavern World Info 항목, 캐릭터 카드의 character_book 항목, JanitorAI 항목.
  /// 세 형식은 같은 뜻의 필드를 camelCase/snake_case, 최상위/`extensions`에 제각각 둔다.
  factory LoreEntryOptions.fromExternalJson(Map<dynamic, dynamic> json) {
    final extensions = json['extensions'] is Map ? json['extensions'] as Map : const {};
    dynamic pick(List<String> keys) {
      for (final source in [json, extensions]) {
        for (final key in keys) {
          if (source[key] != null) return source[key];
        }
      }
      return null;
    }

    final secondary = json['keysecondary'] ?? json['secondary_keys'];
    final secondaryKeys = secondary is List
        ? secondary.map((k) => k.toString())
        : secondary is String
            ? LoreKeywords.split(secondary)
            : const <String>[];
    final scanDepth = _intFrom(pick(['scanDepth', 'scan_depth']));
    return LoreEntryOptions(
      enabled: json['disable'] != true && json['enabled'] != false,
      isConstant: json['constant'] == true,
      // selective가 명시적으로 꺼져 있으면 SillyTavern도 보조 키워드를 무시한다.
      secondaryKeywords: json['selective'] == false ? '' : LoreKeywords.join(secondaryKeys),
      selectiveLogic: _logicFrom(pick(['selectiveLogic'])),
      caseSensitive: pick(['caseSensitive', 'case_sensitive']) == true,
      matchWholeWords: pick(['matchWholeWords', 'match_whole_words']) == true,
      scanDepth: scanDepth != null && scanDepth > 0 ? scanDepth : null,
      insertionOrder: _intFrom(pick(['order', 'insertion_order'])) ?? defaultInsertionOrder,
    );
  }

  static int? _intFrom(dynamic value) =>
      value is num ? value.toInt() : (value is String ? int.tryParse(value.trim()) : null);

  static LoreSelectiveLogic _logicFrom(dynamic value) {
    final index = _intFrom(value) ?? 0;
    return index >= 0 && index < LoreSelectiveLogic.values.length
        ? LoreSelectiveLogic.values[index]
        : LoreSelectiveLogic.andAny;
  }
}
