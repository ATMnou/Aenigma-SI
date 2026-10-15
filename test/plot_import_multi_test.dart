import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:microzed/data/db/database.dart';
import 'package:microzed/data/import/plot_import_service.dart';
import 'package:microzed/data/repositories/character_repository.dart';
import 'package:microzed/data/repositories/intro_entry_repository.dart';

void main() {
  test('importMultiCharacterPlot: 내레이션과 캐릭터 발화를 나눠 저장한다', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final service = PlotImportService(db);

    final result = await service.importMultiCharacterPlot(
      title: '다중 캐릭터 플롯',
      description: '플롯 설명',
      hashtags: ['로맨스', '학교'],
      characters: const [
        ImportedCharacter(name: '김오진', description: '전학생'),
        ImportedCharacter(name: '이화령', description: '일진'),
      ],
      introVersions: [
        const [
          ImportedIntroLine(content: '*아침 교실이 어수선하다.*', isNarrator: true),
          ImportedIntroLine(content: 'ㅅㅂ 너 뭐하냐?', characterName: '이화령'),
          ImportedIntroLine(content: '나는 너희랑 친해지고싶은데...', characterName: '김오진'),
          ImportedIntroLine(content: '알 수 없는 화자의 대사', characterName: '모름'),
        ],
        const [
          ImportedIntroLine(content: '*다음 날.*', isNarrator: true),
        ],
      ],
    );

    expect(result.hadIntro, isTrue);

    final characters = await CharacterRepository(db).getByPlot(result.plotId);
    expect(characters.map((c) => c.name), ['김오진', '이화령']);
    final kimId = characters.first.id;
    final leeId = characters.last.id;

    final versions = await IntroEntryRepository(db).getVersions(result.plotId);
    expect(versions, hasLength(2)); // 기본 버전 + 대안 오프닝 1개

    final firstEntries = await IntroEntryRepository(db).getByVersion(versions.first.id);
    expect(firstEntries, hasLength(4));
    expect(firstEntries[0].type, IntroEntryType.narrator);
    expect(firstEntries[0].characterId, isNull);
    expect(firstEntries[1].characterId, leeId); // 화자 이름 매칭
    expect(firstEntries[2].characterId, kimId);
    expect(firstEntries[3].characterId, kimId); // 모르는 화자는 첫 캐릭터로 귀속

    final secondEntries = await IntroEntryRepository(db).getByVersion(versions.last.id);
    expect(secondEntries.single.type, IntroEntryType.narrator);
  });

  test('importMultiCharacterPlot: 기존 플롯에 병합하면 캐릭터가 뒤에 붙는다', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final service = PlotImportService(db);

    final first = await service.importMultiCharacterPlot(
      title: '원래 플롯',
      description: '설명',
      characters: const [ImportedCharacter(name: '주인공', description: '주인')],
      introVersions: const [],
    );
    final merged = await service.importMultiCharacterPlot(
      title: '다른 플롯',
      description: '설명2',
      characters: const [ImportedCharacter(name: '합류 캐릭터', description: '합류')],
      introVersions: const [
        [ImportedIntroLine(content: '*등장.*', characterName: '합류 캐릭터')],
      ],
      targetPlotId: first.plotId,
    );
    expect(merged.plotId, first.plotId);

    final characters = await CharacterRepository(db).getByPlot(first.plotId);
    expect(characters.map((c) => c.name), ['주인공', '합류 캐릭터']);
    // 병합 캐릭터는 대표 캐릭터가 아니다.
    expect(characters.last.isRepresentative, isFalse);
  });
}
