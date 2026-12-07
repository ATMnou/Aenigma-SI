import 'dart:typed_data';

import '../db/database.dart';
import '../local_image_store.dart';
import '../lore/lore_matcher.dart';
import '../repositories/character_repository.dart';
import '../repositories/intro_entry_repository.dart';
import '../repositories/lorebook_repository.dart';
import '../repositories/plot_repository.dart';
import 'character_card_parser.dart';

/// 다중 캐릭터 가져오기(제타 등)용 캐릭터 한 명.
class ImportedCharacter {
  const ImportedCharacter({required this.name, this.description = '', this.avatarBytes});

  final String name;
  final String description;
  final Uint8List? avatarBytes;
}

/// 다중 캐릭터 가져오기용 인트로 대사 한 줄.
class ImportedIntroLine {
  const ImportedIntroLine({required this.content, this.characterName, this.isNarrator = false});

  final String content;

  /// 내레이션이면 true(characterId 없이 narrator로 저장).
  final bool isNarrator;

  /// 캐릭터 발화면 가져온 캐릭터 이름과 매칭을 시도한다.
  final String? characterName;
}

/// 다중 캐릭터 가져오기용 인트로 버전 하나(첫 버전이 기본 인트로).
typedef ImportedIntroVersion = List<ImportedIntroLine>;

/// [PlotImportService.importAsNewPlot]의 결과. 생성된 plotId와 함께, 카드에 실제로
/// 오프닝(첫 메시지/대안 인사말)이나 로어북 데이터가 있었는지를 알려준다.
/// 일부 카드(특히 "시나리오/RPG" 성향 카드)는 원본부터 오프닝이 비어있을 수 있는데,
/// 이걸 화면에서 구분해 안내할 수 있도록 한다.
class PlotImportResult {
  const PlotImportResult({required this.plotId, required this.hadIntro, required this.hadLorebook});

  final int plotId;
  final bool hadIntro;
  final bool hadLorebook;
}

/// 파싱된 SillyTavern 카드를 실제 플롯/캐릭터/인트로/로어북 레코드로 저장한다.
///
/// 매핑 규칙:
/// - Plot.title/Character.name: 카드 이름(각각 20/10자 제한에 맞춰 자름)
/// - Plot.description: scenario가 있으면 scenario, 없으면 description
/// - Character.description: description + personality + mes_example(대화 예시)
/// - first_mes: 기본 인트로 버전의 캐릭터 발화 한 줄, alternate_greetings: 추가 인트로 버전들
///   (플롯의 '인트로 여러 버전(대안 오프닝)' 기능과 정확히 대응된다)
/// - character_book: 새 로어북을 만들어 이 플롯에 연결
/// - system_prompt/post_history_instructions/depth_prompt: 플롯의 '고급 지침'. 플롯 전체에
///   적용되는 값이라 새 플롯을 만들 때만 저장하고, 기존 플롯에 병합할 때는 건드리지 않는다.
class PlotImportService {
  PlotImportService(AppDatabase db)
      : _plotRepository = PlotRepository(db),
        _characterRepository = CharacterRepository(db),
        _introRepository = IntroEntryRepository(db),
        _lorebookRepository = LorebookRepository(db),
        _imageStore = LocalImageStore();

  final PlotRepository _plotRepository;
  final CharacterRepository _characterRepository;
  final IntroEntryRepository _introRepository;
  final LorebookRepository _lorebookRepository;
  final LocalImageStore _imageStore;

  static const _titleMaxLength = 20;
  static const _nameMaxLength = 10;
  static const _shortIntroMaxLength = 40;
  static const _maxHashtags = 10;

  /// 새 플롯으로 저장하고 결과(plotId + 무엇을 가져왔는지)를 반환한다.
  Future<PlotImportResult> importAsNewPlot(ParsedCharacterCard card) async {
    final characterName = _truncate(card.name, _nameMaxLength);

    String? imagePath;
    final avatarBytes = card.avatarBytes;
    if (avatarBytes != null) {
      imagePath = await _imageStore.saveBytes('card', avatarBytes);
    }

    final plotDescription = card.scenario.isNotEmpty
        ? card.scenario
        : (card.description.isNotEmpty ? card.description : '(가져온 캐릭터 카드)');

    final plotId = await _plotRepository.upsertPlot(
      title: _truncate(card.name, _titleMaxLength),
      description: plotDescription,
      shortIntro: _truncate(card.creatorNotes, _shortIntroMaxLength),
      hashtags: card.tags.take(_maxHashtags).toList(),
      coverImagePath: imagePath,
    );
    if (!card.instructions.isEmpty) {
      await _plotRepository.updateInstructions(
        plotId,
        card.instructions.mapText((text) => _applyPlaceholders(text, characterName)),
      );
    }

    final characterId = await _characterRepository.add(
      plotId: plotId,
      name: characterName.isEmpty ? '캐릭터 1' : characterName,
      description: _buildCharacterDescription(card),
      imagePath: imagePath,
      isRepresentative: true,
      sortOrder: 0,
    );

    final hadIntro = await _importIntro(plotId, characterId, characterName, card);
    final hadLorebook = await _importLorebook(plotId, card);

    return PlotImportResult(plotId: plotId, hadIntro: hadIntro, hadLorebook: hadLorebook);
  }

  /// [importAsNewPlot]과 달리 새 플롯을 만들지 않고, 기존 [plotId]에 카드의 캐릭터를
  /// 대표 캐릭터가 아닌 추가 캐릭터로 얹는다(기존 캐릭터/인트로/프로필은 손대지 않음).
  /// 카드에 로어북이 있으면, [mergeLorebookId]가 주어졌을 때 그 기존 로어북에 항목을
  /// 이어 붙이고, 없으면 예전처럼 새 로어북을 만들어 이 플롯에 추가로 연결한다(기존에
  /// 이 플롯에 연결돼 있던 다른 로어북 링크는 그대로 유지된다).
  Future<PlotImportResult> mergeIntoPlot(
    int plotId,
    ParsedCharacterCard card, {
    int? mergeLorebookId,
  }) async {
    final characterName = _truncate(card.name, _nameMaxLength);

    String? imagePath;
    final avatarBytes = card.avatarBytes;
    if (avatarBytes != null) {
      imagePath = await _imageStore.saveBytes('card', avatarBytes);
    }

    final existingCharacters = await _characterRepository.getByPlot(plotId);
    final characterId = await _characterRepository.add(
      plotId: plotId,
      name: characterName.isEmpty ? '캐릭터 1' : characterName,
      description: _buildCharacterDescription(card),
      imagePath: imagePath,
      isRepresentative: false,
      sortOrder: existingCharacters.length,
    );

    final hadIntro = await _importIntro(plotId, characterId, characterName, card);
    final hadLorebook = await _importLorebook(plotId, card, mergeLorebookId: mergeLorebookId);

    return PlotImportResult(plotId: plotId, hadIntro: hadIntro, hadLorebook: hadLorebook);
  }

  /// 다중 캐릭터 플롯(제타 등)을 가져온다. [targetPlotId]가 null이면 새 플롯을
  /// 만들고, 아니면 그 플롯에 캐릭터들을 추가한다(기존 데이터는 손대지 않음).
  ///
  /// 인트로는 버전별 대사 목록으로 받는다: 내레이션 라인은 narrator로, 캐릭터
  /// 라인은 이름이 맞는 캐릭터(없으면 첫 캐릭터)의 발화로 저장한다.
  Future<PlotImportResult> importMultiCharacterPlot({
    required String title,
    required String description,
    String creatorNotes = '',
    List<String> hashtags = const [],
    Uint8List? coverBytes,
    required List<ImportedCharacter> characters,
    List<ImportedIntroVersion> introVersions = const [],
    int? targetPlotId,
  }) async {
    String? imagePath;
    if (coverBytes != null) {
      imagePath = await _imageStore.saveBytes('card', coverBytes);
    }
    final plotId = targetPlotId ??
        await _plotRepository.upsertPlot(
          title: _truncate(title, _titleMaxLength),
          description: description.isNotEmpty ? description : '(가져온 캐릭터 카드)',
          shortIntro: _truncate(creatorNotes, _shortIntroMaxLength),
          hashtags: hashtags.take(_maxHashtags).toList(),
          coverImagePath: imagePath,
        );

    final existingCharacters = await _characterRepository.getByPlot(plotId);
    final characterIdsByName = <String, int>{};
    var fallbackCharacterId = existingCharacters.isEmpty ? null : existingCharacters.first.id;
    var sortOrder = existingCharacters.length;
    for (var i = 0; i < characters.length; i++) {
      final character = characters[i];
      String? charImagePath;
      if (character.avatarBytes != null) {
        charImagePath = await _imageStore.saveBytes('card', character.avatarBytes!);
      }
      final characterName = _truncate(character.name, _nameMaxLength);
      final characterId = await _characterRepository.add(
        plotId: plotId,
        name: characterName.isEmpty ? '캐릭터 ${sortOrder + 1}' : characterName,
        description: character.description,
        imagePath: charImagePath,
        isRepresentative: existingCharacters.isEmpty && i == 0,
        sortOrder: sortOrder++,
      );
      if (characterName.isNotEmpty) {
        characterIdsByName[character.name.trim()] = characterId;
      }
      fallbackCharacterId ??= characterId;
    }

    var hadIntro = false;
    var firstVersion = true;
    for (final version in introVersions) {
      if (version.isEmpty) continue;
      final versionId = firstVersion
          ? await _introRepository.ensureDefaultVersion(plotId)
          : await _introRepository.addVersion(plotId);
      firstVersion = false;
      for (final line in version) {
        if (line.isNarrator) {
          await _introRepository.add(
            plotId: plotId,
            introVersionId: versionId,
            characterId: null,
            type: IntroEntryType.narrator,
            content: line.content,
          );
        } else {
          // 화자 이름이 가져온 캐릭터와 맞으면 그 캐릭터, 아니면 첫 캐릭터 발화로 본다.
          await _introRepository.add(
            plotId: plotId,
            introVersionId: versionId,
            characterId:
                characterIdsByName[line.characterName?.trim() ?? ''] ?? fallbackCharacterId,
            type: IntroEntryType.character,
            content: line.content,
          );
        }
      }
      hadIntro = true;
    }

    return PlotImportResult(plotId: plotId, hadIntro: hadIntro, hadLorebook: false);
  }

  /// 인트로를 실제로 만들었으면 true, 카드에 오프닝이 아예 없어서 건너뛰었으면 false.
  Future<bool> _importIntro(
    int plotId,
    int characterId,
    String characterName,
    ParsedCharacterCard card,
  ) async {
    final greetings = [
      if (card.firstMessage.isNotEmpty) card.firstMessage,
      ...card.alternateGreetings,
    ];
    if (greetings.isEmpty) return false;

    final firstVersionId = await _introRepository.ensureDefaultVersion(plotId);
    await _introRepository.add(
      plotId: plotId,
      introVersionId: firstVersionId,
      characterId: characterId,
      type: IntroEntryType.character,
      content: _applyPlaceholders(greetings.first, characterName),
    );

    for (final greeting in greetings.skip(1)) {
      final versionId = await _introRepository.addVersion(plotId);
      await _introRepository.add(
        plotId: plotId,
        introVersionId: versionId,
        characterId: characterId,
        type: IntroEntryType.character,
        content: _applyPlaceholders(greeting, characterName),
      );
    }
    return true;
  }

  /// 로어북을 실제로 만들었으면(또는 기존 로어북에 항목을 추가했으면) true, 카드에
  /// character_book이 없어서 건너뛰었으면 false. [mergeLorebookId]가 주어지면 새 로어북을
  /// 만들지 않고 그 로어북에 항목만 이어 붙인다. 이 플롯에 이미 연결돼 있던 다른 로어북
  /// 링크는 [setLorebookLinksForPlot]이 덮어쓰지 않도록 기존 링크와 합쳐서 저장한다.
  Future<bool> _importLorebook(int plotId, ParsedCharacterCard card, {int? mergeLorebookId}) async {
    if (card.loreEntries.isEmpty) return false;
    int lorebookId;
    if (mergeLorebookId != null) {
      lorebookId = mergeLorebookId;
    } else {
      final bookName = card.bookName?.trim() ?? '';
      final title = bookName.isNotEmpty ? bookName : '${card.name} 세계관';
      lorebookId = await _lorebookRepository.upsert(title: title, scanDepth: card.bookScanDepth);
    }
    for (final entry in card.loreEntries) {
      final entryId = await _lorebookRepository.addEntry(lorebookId);
      await _lorebookRepository.updateEntry(
        id: entryId,
        title: entry.name ?? '',
        keywords: LoreKeywords.join(entry.keys),
        content: entry.content,
        options: entry.options,
      );
    }
    final existingLinks = await _lorebookRepository.linkedLorebookIds(plotId);
    await _lorebookRepository.setLorebookLinksForPlot(plotId, {...existingLinks, lorebookId});
    return true;
  }

  String _buildCharacterDescription(ParsedCharacterCard card) {
    final parts = <String>[];
    if (card.description.isNotEmpty) parts.add(card.description);
    if (card.personality.isNotEmpty) parts.add('[성격]\n${card.personality}');
    if (card.exampleDialogue.isNotEmpty) {
      parts.add('[대화 예시]\n${_cleanExampleDialogue(card.exampleDialogue)}');
    }
    return parts.join('\n\n');
  }

  String _cleanExampleDialogue(String raw) {
    return raw.replaceAll(RegExp('<START>', caseSensitive: false), '').trim();
  }

  /// SillyTavern의 `{{char}}`/`<BOT>`은 이 시점에 실제 캐릭터 이름으로 바꿔 넣는다.
  /// `{{user}}`/`<USER>`는 채팅 화면이 대화 프로필 이름으로 실시간 치환하므로 `{{user}}`
  /// 형태로만 통일해서 남겨둔다.
  String _applyPlaceholders(String text, String characterName) {
    final name = characterName.isEmpty ? '캐릭터' : characterName;
    return text
        .replaceAll(RegExp('\\{\\{char\\}\\}', caseSensitive: false), name)
        .replaceAll(RegExp('<BOT>', caseSensitive: false), name)
        .replaceAll(RegExp('<USER>', caseSensitive: false), '{{user}}');
  }

  String _truncate(String text, int maxLength) {
    final trimmed = text.trim();
    return trimmed.length <= maxLength ? trimmed : trimmed.substring(0, maxLength);
  }
}
