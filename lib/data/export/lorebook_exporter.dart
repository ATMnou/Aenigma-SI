import 'dart:convert';
import 'dart:typed_data';

import '../db/database.dart';
import '../lore/lore_matcher.dart';

/// [LorebookEntry] 목록을 SillyTavern World Info JSON으로 직렬화한다.
/// `keywords`는 이 앱에서 콤마로 join해 저장하므로, 내보낼 때는 다시 배열로 나눈다.
class LorebookExporter {
  /// World Info 파일에는 로어북 단위 스캔 깊이가 없어서, [bookScanDepth]를 항목에 풀어 쓴다.
  static Uint8List toWorldInfoJson(List<LorebookEntry> entries, {int? bookScanDepth}) {
    final entriesMap = <String, dynamic>{};
    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final secondaryKeys = LoreKeywords.split(entry.secondaryKeywords);
      entriesMap['$i'] = {
        'uid': i,
        'key': LoreKeywords.split(entry.keywords),
        'keysecondary': secondaryKeys,
        'comment': entry.title,
        'content': entry.content,
        'constant': entry.isConstant,
        'selective': true,
        'selectiveLogic': entry.selectiveLogic.index,
        'order': entry.insertionOrder,
        'position': 0,
        'disable': !entry.enabled,
        'displayIndex': i,
        'scanDepth': entry.scanDepth ?? bookScanDepth,
        'caseSensitive': entry.caseSensitive,
        'matchWholeWords': entry.matchWholeWords,
      };
    }
    final json = {'entries': entriesMap};
    return Uint8List.fromList(utf8.encode(const JsonEncoder.withIndent('  ').convert(json)));
  }
}
