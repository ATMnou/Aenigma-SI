import '../lore/lore_entry_options.dart';
import '../lore/lore_matcher.dart';

/// 파싱된 로어북 항목 하나(SillyTavern World Info 또는 JanitorAI 스크립트에서 정규화한 결과).
class ParsedLorebookEntryData {
  const ParsedLorebookEntryData({
    required this.keywords,
    required this.content,
    this.title,
    this.options = const LoreEntryOptions(),
  });

  final List<String> keywords;
  final String content;
  final String? title;
  final LoreEntryOptions options;
}

class LorebookParseException implements Exception {
  LorebookParseException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// SillyTavern World Info JSON(`{"entries": {...}}`)과 JanitorAI 스타일 평평한 배열
/// (`hogwart.json`과 동일한 구조 - 최상위가 항목 객체들의 배열)을 모두 이 앱의 필드로 정규화한다.
///
/// 활성화 조건(constant/보조 키워드/대소문자/단어 단위/스캔 깊이/삽입 순서)은
/// [LoreEntryOptions]로 옮기고, 꺼진 항목도 꺼진 상태로 가져온다. 런타임이 지원하지 않는
/// 필드(probability/priority/sticky/inclusion group 등)는 버린다.
class LorebookParser {
  static List<ParsedLorebookEntryData> parseJson(dynamic json) {
    if (json is Map) {
      return _parseWorldInfo(Map<String, dynamic>.from(json));
    }
    if (json is List) {
      return _parseJanitorArray(json);
    }
    throw LorebookParseException('로어북 JSON 형식을 해석하지 못했어요.');
  }

  /// SillyTavern World Info: `{"entries": {"0": {...}, "1": {...}}}` (배열 형태도 허용).
  static List<ParsedLorebookEntryData> _parseWorldInfo(Map<String, dynamic> json) {
    final entriesRaw = json['entries'];
    final rawEntries = <dynamic>[];
    if (entriesRaw is Map) {
      rawEntries.addAll(entriesRaw.values);
    } else if (entriesRaw is List) {
      rawEntries.addAll(entriesRaw);
    } else {
      throw LorebookParseException('이 JSON에서 로어북 항목(entries)을 찾지 못했어요.');
    }

    final result = <ParsedLorebookEntryData>[];
    for (final e in rawEntries) {
      if (e is! Map) continue;
      final entry = Map<String, dynamic>.from(e);
      final keywords = _stringList(entry, ['key', 'keys']);
      final content = _str(entry, ['content']).trim();
      if (content.isEmpty) continue;
      result.add(ParsedLorebookEntryData(
        keywords: keywords,
        content: content,
        title: _strOrNull(entry, ['comment', 'name']),
        options: LoreEntryOptions.fromExternalJson(entry),
      ));
    }
    return result;
  }

  /// JanitorAI 스타일: 최상위가 항목 객체들의 배열(`hogwart.json` 참고).
  static List<ParsedLorebookEntryData> _parseJanitorArray(List<dynamic> entries) {
    final result = <ParsedLorebookEntryData>[];
    for (final e in entries) {
      if (e is! Map) continue;
      final entry = Map<String, dynamic>.from(e);
      final keywords = _stringList(entry, ['key', 'keys']);
      final content = _str(entry, ['content']).trim();
      if (content.isEmpty) continue;
      result.add(ParsedLorebookEntryData(
        keywords: keywords,
        content: content,
        title: _strOrNull(entry, ['comment', 'name']),
        options: LoreEntryOptions.fromExternalJson(entry),
      ));
    }
    return result;
  }

  static List<String> _stringList(Map data, List<String> keys) {
    for (final k in keys) {
      final v = data[k];
      if (v is List) {
        return v.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
      }
      if (v is String && v.trim().isNotEmpty) {
        return LoreKeywords.split(v);
      }
    }
    return const [];
  }

  static String _str(Map data, List<String> keys) {
    for (final k in keys) {
      final v = data[k];
      if (v is String && v.isNotEmpty) return v;
    }
    return '';
  }

  static String? _strOrNull(Map data, List<String> keys) {
    final v = _str(data, keys);
    return v.isEmpty ? null : v;
  }
}
