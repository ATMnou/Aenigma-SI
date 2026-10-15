// Zeta 실제 페이지 소스(DOM+SSR) → 파서 → 다중 캐릭터 가져오기까지의
// 엔드투엔드 검증. build/real_zeta_source.txt는 브라우저에서 뽑은 실제 소스다.
// 소스 파일이 없으면 스킵된다.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:microzed/data/db/database.dart';
import 'package:microzed/data/explore/site_character_extractor.dart';
import 'package:microzed/data/import/plot_import_service.dart';
import 'package:microzed/data/repositories/character_repository.dart';
import 'package:microzed/data/repositories/intro_entry_repository.dart';
import 'package:microzed/data/repositories/plot_repository.dart';

void main() {
  test('e2e: Zeta 실제 소스를 다중 캐릭터 플롯으로 가져온다', () async {
    final sourceFile = File('build/real_zeta_source.txt');
    if (!sourceFile.existsSync()) return;
    var source = sourceFile.readAsStringSync();
    final url = File('build/real_zeta_url.txt').readAsStringSync();
    // 앱과 동일: SPA 진입 시 DOM에 데이터가 없으므로 SSR HTML을 합쳐 파싱한다.
    final ssr = File('build/spa_ssr.html');
    if (ssr.existsSync()) source = '$source\n${ssr.readAsStringSync()}';

    final draft = SiteCharacterExtractor.parse(url: url, pageSource: source);
    expect(draft, isNotNull, reason: 'SSR 보강 시 플롯 데이터를 찾아야 한다');
    expect(draft!.characters, isNotEmpty, reason: '제타 플롯은 캐릭터 배열을 가져야 한다');

    // 앱의 _importZetaMultiCharacter 흐름과 동일하게(이미지 다운로드는 생략).
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final result = await PlotImportService(db).importMultiCharacterPlot(
      title: draft.name,
      description: draft.description,
      creatorNotes: draft.creatorName.isEmpty ? '' : 'by ${draft.creatorName}',
      hashtags: draft.tags,
      characters: [
        for (final c in draft.characters)
          ImportedCharacter(name: c.name, description: c.description),
      ],
      introVersions: [
        for (final version in draft.introVersions)
          [
            for (final m in version)
              ImportedIntroLine(
                content: m.content,
                isNarrator: m.isNarrator,
                characterName: m.senderName,
              ),
          ],
      ],
    );

    final plots = await PlotRepository(db).watchAll().first;
    expect(plots, hasLength(1));
    // ignore: avoid_print
    print('''
plotId: ${result.plotId}
plot.title: ${plots.single.plot.title}
plot.description head: ${plots.single.plot.description.substring(0, plots.single.plot.description.length.clamp(0, 80))}
plot.hashtags: ${plots.single.plot.hashtags}
hadIntro: ${result.hadIntro}''');

    final characters = await CharacterRepository(db).getByPlot(result.plotId);
    // ignore: avoid_print
    print('''
characterCount: ${characters.length}
characters: ${characters.map((c) => c.name).join(', ')}''');
    expect(characters.length, draft.characters.length,
        reason: '플롯의 캐릭터 수만큼 저장돼야 한다');

    // 인트로: 각 버전의 대사가 저장돼 있어야 한다.
    final versions = await IntroEntryRepository(db).getVersions(result.plotId);
    expect(versions, isNotEmpty);
    final firstEntries = await IntroEntryRepository(db).getByVersion(versions.first.id);
    expect(firstEntries, isNotEmpty);
    // ignore: avoid_print
    print('''
introVersions: ${versions.length}
firstIntroEntries: ${firstEntries.length}
firstEntry head: ${firstEntries.first.content.substring(0, firstEntries.first.content.length.clamp(0, 60))}''');
    expect(result.hadIntro, isTrue);
  });
}
