// 실제 페이지 소스(build/real_*.txt)로 파서를 검증하는 일회성 통합 점검 스크립트.
// flutter test test/real_source_check_test.dart --plain-name 'real'
// 빌드 아티팩트가 없으면 스킵된다(CI 영향 없음).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:microzed/data/explore/site_character_extractor.dart';

void main() {
  test('real: JanitorAI source', () {
    final file = File('build/real_jai_source.txt');
    if (!file.existsSync()) return;
    final source = file.readAsStringSync();
    final url = File('build/real_jai_url.txt').readAsStringSync();
    final draft = SiteCharacterExtractor.parse(url: url, pageSource: source);
    expect(draft, isNotNull);
    // ignore: avoid_print
    print('''
name: ${draft!.name}
creator: ${draft.creatorName}
description(len): ${draft.description.length}
personality(len): ${draft.personality.length}
scenario(len): ${draft.scenario.length}
firstMessage(len): ${draft.firstMessage.length}
altGreetings: ${draft.alternateGreetings.length}
tags: ${draft.tags}
avatar: ${draft.avatarUrl}
hidden: ${draft.hiddenDefinition}
needsLogin: ${draft.needsLogin}
importable: ${draft.importable}
personality head: ${draft.personality.isEmpty ? '' : draft.personality.substring(0, 80)}''');
    expect(draft.name, isNotEmpty);
    expect(draft.importable, isTrue);
  });

  test('real: Zeta source', () {
    final file = File('build/real_zeta_source.txt');
    if (!file.existsSync()) return;
    var source = file.readAsStringSync();
    final url = File('build/real_zeta_url.txt').readAsStringSync();
    // 앱과 동일: SPA로 진입한 DOM 소스면 SSR HTML을 합쳐 파싱한다.
    final ssr = File('build/spa_ssr.html');
    if (ssr.existsSync()) source = '$source\n${ssr.readAsStringSync()}';
    final draft = SiteCharacterExtractor.parse(url: url, pageSource: source);
    expect(draft, isNotNull);
    // 설명 전문 덤프(임시 진단).
    try {
      File('build/zeta_description_dump.txt')
          .writeAsStringSync(draft!.description, flush: true);
    } catch (_) {}
    // ignore: avoid_print
    print('''
name: ${draft!.name}
creator: ${draft.creatorName}
description head: ${draft.description.isEmpty ? '' : draft.description.substring(0, 120)}
description(len): ${draft.description.length}
firstMessage: ${draft.firstMessage}
altGreetings: ${draft.alternateGreetings.length}
tags: ${draft.tags}
avatar: ${draft.avatarUrl}
importable: ${draft.importable}''');
    expect(draft.name, isNotEmpty);
  });
}
