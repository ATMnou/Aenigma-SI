import 'dart:math';

import 'package:intl/intl.dart';

/// SillyTavern 카드/로어북에 흔히 쓰이는 매크로를 푼다.
///
/// - `{{random::a::b}}`, `{{random:a,b}}`: 풀 때마다 무작위로 하나
/// - `{{pick::a::b}}`: 같은 [pickSeed]에서는 항상 같은 하나
/// - `{{roll:1d20}}`, `{{roll:3d6+2}}`, `{{roll:6}}`: 주사위
/// - `{{time}}`, `{{date}}`, `{{weekday}}`, `{{isotime}}`, `{{isodate}}`
/// - `{{newline}}`, `{{space}}`, `{{trim}}`, `{{noop}}`, `{{// 주석}}`
///
/// `{{user}}`는 화면과 모델이 그대로 쓰는 토큰이라 풀지 않고, 표기(`{{User}}`, `<USER>`)만
/// 통일한다. 모르는 매크로는 원문 그대로 둔다.
class PromptMacros {
  const PromptMacros._();

  static final _macro = RegExp(r'\{\{([^{}]*)\}\}');
  static final _user = RegExp(r'\{\{\s*user\s*\}\}|<USER>', caseSensitive: false);
  static final _char = RegExp(r'\{\{\s*char\s*\}\}|<BOT>', caseSensitive: false);
  static final _trim = RegExp(r'(?:\r?\n)*\{\{trim\}\}(?:\r?\n)*', caseSensitive: false);
  static final _call = RegExp(r'^\s*([a-z]+)(?:\s*::?\s*|\s+|$)([\s\S]*)$', caseSensitive: false);
  static final _dice = RegExp(r'^(\d*)d(\d+)\s*([+-]\s*\d+)?$', caseSensitive: false);

  /// `{{user}}`를 감춰두는 자리(사용자 정의 영역 문자라 본문과 겹치지 않는다). 덕분에
  /// `{{random::{{user}}::모두}}`처럼 안에 들어 있어도 바깥 매크로를 풀 수 있다.
  static const _userSentinel = '';

  /// [charName]이 null이면 `{{char}}`는 그대로 남긴다.
  static String resolve(
    String text, {
    String? charName,
    Object pickSeed = '',
    Random? random,
    DateTime? now,
  }) {
    var result = text.replaceAll(_user, '{{user}}');
    if (charName != null) result = result.replaceAll(_char, charName);
    if (!result.contains('{{')) return result;

    final rng = random ?? Random();
    final time = now ?? DateTime.now();
    final pickCounts = <String, int>{};
    result = result.replaceAll('{{user}}', _userSentinel).replaceAll(_trim, '');

    // 가장 안쪽 매크로부터 풀기 때문에, 중첩된 만큼만 반복하면 더 바뀌지 않는다.
    for (var pass = 0; pass < 8; pass++) {
      final next = result.replaceAllMapped(_macro, (match) {
        final body = match.group(1)!;
        if (body.trimLeft().startsWith('//')) return '';
        final call = _call.firstMatch(body);
        if (call == null) return match.group(0)!;
        final args = call.group(2)!;
        return switch (call.group(1)!.toLowerCase()) {
              'random' => _choose(args, rng),
              'pick' => _choose(
                  args,
                  Random(_stableHash(
                    '$pickSeed|$body|${pickCounts.update(body, (n) => n + 1, ifAbsent: () => 0)}',
                  )),
                ),
              'roll' => _roll(args.trim(), rng),
              'time' when args.isEmpty => DateFormat('HH:mm', 'en_US').format(time),
              'isotime' when args.isEmpty => DateFormat('HH:mm', 'en_US').format(time),
              'date' when args.isEmpty => '${time.year}년 ${time.month}월 ${time.day}일',
              'isodate' when args.isEmpty => DateFormat('yyyy-MM-dd', 'en_US').format(time),
              'weekday' when args.isEmpty => '${'월화수목금토일'[time.weekday - 1]}요일',
              'newline' => '\n' * (int.tryParse(args.trim()) ?? 1).clamp(0, 20),
              'space' => ' ' * (int.tryParse(args.trim()) ?? 1).clamp(0, 20),
              'noop' => '',
              _ => null,
            } ??
            match.group(0)!;
      });
      if (next == result) break;
      result = next;
    }
    return result.replaceAll(_userSentinel, '{{user}}');
  }

  static String? _choose(String args, Random rng) {
    if (args.trim().isEmpty) return null;
    final options = args.contains('::')
        ? args.split('::')
        // `\,`는 구분자가 아니라 글자 그대로의 콤마다.
        : args.split(RegExp(r'(?<!\\),')).map((o) => o.replaceAll(r'\,', ',')).toList();
    return options[rng.nextInt(options.length)].trim();
  }

  static String? _roll(String formula, Random rng) {
    final match = _dice.firstMatch(RegExp(r'^\d+$').hasMatch(formula) ? '1d$formula' : formula);
    if (match == null) return null;
    final count = match.group(1)!.isEmpty ? 1 : int.tryParse(match.group(1)!) ?? 0;
    final sides = int.tryParse(match.group(2)!) ?? 0;
    if (count < 1 || count > 1000 || sides < 1 || sides > 1000000) return null;
    var total = int.parse((match.group(3) ?? '0').replaceAll(RegExp(r'\s'), ''));
    for (var i = 0; i < count; i++) {
      total += rng.nextInt(sides) + 1;
    }
    return '$total';
  }

  /// FNV-1a. [String.hashCode]는 실행할 때마다 같다는 보장이 없어서 쓸 수 없다.
  static int _stableHash(String text) {
    var hash = 0x811c9dc5;
    for (final unit in text.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return hash;
  }
}
