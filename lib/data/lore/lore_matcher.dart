import '../db/database.dart';

/// DB에 콤마로 이어 저장하는 키워드 문자열을 다룬다. `/패턴/플래그` 꼴의 정규식 키는
/// 안에 콤마가 있어도 나누지 않는다.
class LoreKeywords {
  const LoreKeywords._();

  /// 키워드 자리에서 시작하는 정규식 리터럴. 뒤에 콤마나 문자열 끝이 와야 한다.
  static final _regexToken = RegExp(r'\s*(/(?:\\.|[^/\\\n])+/[gimsuy]*)\s*(?=,|$)');

  static List<String> split(String raw) {
    final result = <String>[];
    var index = 0;
    while (index < raw.length) {
      final regex = _regexToken.matchAsPrefix(raw, index);
      if (regex != null) {
        result.add(regex.group(1)!);
        index = regex.end + 1;
        continue;
      }
      final comma = raw.indexOf(',', index);
      final end = comma == -1 ? raw.length : comma;
      final token = raw.substring(index, end).trim();
      if (token.isNotEmpty) result.add(token);
      index = end + 1;
    }
    return result;
  }

  static String join(Iterable<String> keys) =>
      keys.map((k) => k.trim()).where((k) => k.isNotEmpty).join(',');
}

/// 키워드 활성화 규칙. SillyTavern `world-info.js`의 matchKeys/checkWorldInfo를 따른다.
class LoreMatcher {
  const LoreMatcher._();

  static final _regexLiteral = RegExp(r'^/((?:\\.|[^/\\])+)/([gimsuy]*)$', dotAll: true);

  /// [messages]는 시간순 대화 본문. [bookScanDepth]는 항목에 scanDepth가 없을 때의 기본값이고,
  /// 둘 다 null이면 대화 전체에서 찾는다.
  static bool isActive(LorebookEntry entry, List<String> messages, {int? bookScanDepth}) {
    if (!entry.enabled || entry.content.trim().isEmpty) return false;
    if (entry.isConstant) return true;

    final depth = entry.scanDepth ?? bookScanDepth;
    final scanned = depth != null && depth > 0 && messages.length > depth
        ? messages.sublist(messages.length - depth)
        : messages;
    final text = scanned.join('\n');

    bool matches(String key) => matchKey(
          text,
          key,
          caseSensitive: entry.caseSensitive,
          wholeWords: entry.matchWholeWords,
        );

    if (!LoreKeywords.split(entry.keywords).any(matches)) return false;
    final secondary = LoreKeywords.split(entry.secondaryKeywords);
    if (secondary.isEmpty) return true;
    return switch (entry.selectiveLogic) {
      LoreSelectiveLogic.andAny => secondary.any(matches),
      LoreSelectiveLogic.notAll => !secondary.every(matches),
      LoreSelectiveLogic.notAny => !secondary.any(matches),
      LoreSelectiveLogic.andAll => secondary.every(matches),
    };
  }

  static bool matchKey(String text, String key, {bool caseSensitive = false, bool wholeWords = false}) {
    final regex = _parseRegex(key);
    if (regex != null) return regex.hasMatch(text);

    final haystack = caseSensitive ? text : text.toLowerCase();
    final needle = caseSensitive ? key : key.toLowerCase();
    if (!wholeWords || needle.contains(RegExp(r'\s'))) return haystack.contains(needle);
    // \W는 ASCII 기준이라 한글은 항상 경계로 취급된다. 덕분에 "마법"이 "마법을"처럼
    // 조사가 붙은 형태와도 맞는다(SillyTavern과 같은 동작).
    return RegExp('(?:^|\\W)${RegExp.escape(needle)}(?:\$|\\W)').hasMatch(haystack);
  }

  /// `/패턴/플래그`가 아니거나 문법이 잘못됐으면 null(일반 문자열로 취급).
  static RegExp? _parseRegex(String key) {
    final match = _regexLiteral.firstMatch(key);
    if (match == null) return null;
    final flags = match.group(2)!;
    try {
      return RegExp(
        match.group(1)!.replaceAll(r'\/', '/'),
        caseSensitive: !flags.contains('i'),
        multiLine: flags.contains('m'),
        dotAll: flags.contains('s'),
        unicode: flags.contains('u'),
      );
    } on FormatException {
      return null;
    }
  }
}
