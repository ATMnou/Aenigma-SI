import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:microzed/data/ai/message_format_parser.dart';
import 'package:microzed/data/db/database.dart';
import 'package:microzed/data/repositories/ai_preset_repository.dart';
import 'package:microzed/data/repositories/character_repository.dart';
import 'package:microzed/data/repositories/chat_message_repository.dart';
import 'package:microzed/data/repositories/chat_session_repository.dart';
import 'package:microzed/data/repositories/chat_turn_repository.dart';
import 'package:microzed/data/repositories/lorebook_repository.dart';
import 'package:microzed/data/repositories/plot_repository.dart';
import 'package:microzed/data/theme/palette_scope.dart';
import 'package:microzed/l10n/app_localizations.dart';
import 'package:microzed/l10n/app_localizations_ko.dart';
import 'package:microzed/screens/ai_preset_edit_screen.dart';
import 'package:microzed/screens/chat_screen.dart';
import 'package:microzed/screens/lorebook_edit_screen.dart';
import 'package:microzed/screens/plot_edit_screen.dart';
import 'package:microzed/screens/vn_plot_edit_screen.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// 화면들이 쓰는 [AppDatabase.instance]가 실제 사용자 DB 대신 임시 폴더에 열리게 한다.
class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this._path);

  final String _path;

  @override
  Future<String?> getApplicationSupportPath() async => _path;

  @override
  Future<String?> getApplicationDocumentsPath() async => _path;

  @override
  Future<String?> getTemporaryPath() async => _path;
}

void main() {
  final l10n = AppLocalizationsKo();
  late Directory dir;

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('microzed_screens_');
    PathProviderPlatform.instance = _FakePathProviderPlatform(dir.path);
    // testWidgets의 가짜 시계 안에서 처음 열면 연결이 끝나지 않으므로 여기서 미리 연다.
    await AppDatabase.instance.customSelect('SELECT 1').get();
  });

  tearDownAll(() async {
    await AppDatabase.instance.close();
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows에서 DB 파일 잠금이 늦게 풀리는 경우. 임시 폴더라 남아도 괜찮다.
    }
  });

  // DB는 실제 비동기로 동작하므로, 가짜 시계와 번갈아 돌려야 화면이 갱신된다.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(360, 690);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => PaletteScope(child: child!),
        home: const Scaffold(),
      ),
    );
    tester.state<NavigatorState>(find.byType(Navigator)).push(MaterialPageRoute<void>(builder: (_) => screen));
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  Finder fieldWith(String text) => find.widgetWithText(TextField, text);

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.dragUntilVisible(finder, find.byType(Scrollable).hitTestable().first, const Offset(0, -150));
    await tester.pump();
  }

  testWidgets('로어북 편집: 활성화 조건을 고쳐 저장한다', (tester) async {
    final repo = LorebookRepository(AppDatabase.instance);
    final id = (await tester.runAsync(() async {
      final id = await repo.upsert(title: '로어북', shortIntro: '소개', scanDepth: 3);
      final entryId = await repo.addEntry(id);
      await repo.updateEntry(id: entryId, title: '마을', keywords: '마을', content: '설명');
      return id;
    }))!;
    await open(tester, LorebookEditScreen(lorebookId: id));
    await scrollTo(tester, find.text(l10n.lorebookEntryAdvancedTitle));
    await tap(tester, find.text(l10n.lorebookEntryAdvancedTitle));
    await scrollTo(tester, find.text(l10n.lorebookEntryWholeWordsLabel));
    await tap(tester, find.text(l10n.lorebookEntryWholeWordsLabel));
    await tap(tester, find.text(l10n.lorebookEntryConstantLabel));
    await tap(tester, find.text(l10n.plotEditSaveButtonEdit));
    final (book, entry) = (await tester.runAsync(
      () async => (await repo.getById(id), await AppDatabase.instance.select(AppDatabase.instance.lorebookEntries).getSingle()),
    ))!;
    expect(book!.scanDepth, 3);
    expect(entry.matchWholeWords, true);
    expect(entry.isConstant, true);
    expect(entry.enabled, true);
    await close(tester);
  });

  testWidgets('프리셋 편집: 새 샘플러 값을 불러오고 저장해도 유지된다', (tester) async {
    final repo = AiPresetRepository(AppDatabase.instance);
    final id = (await tester.runAsync(
      () => repo.upsert(
        name: 'p',
        description: 'd',
        baseUrl: 'https://example.test/v1',
        modelName: 'm',
        apiKey: 'k',
        minP: 0.05,
        repetitionPenalty: 1.1,
        seed: 42,
        stopSequences: '유저:\n\\n',
        contextTokens: 32000,
      ),
    ))!;
    await open(tester, AiPresetEditScreen(presetId: id));
    await tap(tester, find.text(l10n.aiPresetSaveButton));
    final preset = (await tester.runAsync(() => repo.getById(id)))!;
    expect(preset.minP, 0.05);
    expect(preset.repetitionPenalty, 1.1);
    expect(preset.seed, 42);
    expect(preset.stopSequences, '유저:\n\\n');
    expect(preset.contextTokens, 32000);
    await close(tester);
  });

  for (final type in [PlotType.storyChat, PlotType.visualNovel]) {
    testWidgets('플롯 편집($type): 고급 지침 화면이 열린다', (tester) async {
      final repo = PlotRepository(AppDatabase.instance);
      final id = (await tester.runAsync(() async {
        final db = AppDatabase.instance;
        final id = await repo.upsertPlot(title: '플롯', description: '설명', plotType: type);
        await (db.update(db.plots)..where((p) => p.id.equals(id)))
            .write(const PlotsCompanion(postHistoryInstructions: Value('짧게 답해')));
        return id;
      }))!;
      await open(
        tester,
        type == PlotType.storyChat ? PlotEditScreen(plotId: id) : VnPlotEditScreen(plotId: id),
      );
      for (final tab in find.byType(Tab).evaluate().toList()) {
        if (find.text(l10n.plotInstructionsTitle).evaluate().isNotEmpty) break;
        await tester.tap(find.byWidget(tab.widget));
        await settle(tester);
        for (var i = 0; i < 12 && find.text(l10n.plotInstructionsTitle).evaluate().isEmpty; i++) {
          await tester.drag(find.byType(ListView).hitTestable().first, const Offset(0, -300));
          await tester.pump();
        }
      }
      expect(find.text(l10n.plotInstructionsTitle), findsOneWidget);
      expect(fieldWith('짧게 답해'), findsOneWidget);
      await close(tester);
    });
  }

  testWidgets('채팅 메뉴: 작가 노트와 기억을 저장하고 이어쓰기 버튼이 보인다', (tester) async {
    final db = AppDatabase.instance;
    final sessions = ChatSessionRepository(db);
    final sessionId = (await tester.runAsync(() async {
      final plotId = await PlotRepository(db).upsertPlot(title: '플롯', description: '설명');
      final characterId =
          await CharacterRepository(db).add(plotId: plotId, name: '루나', description: '', isRepresentative: true);
      final sessionId = await sessions.createSession(plotId: plotId);
      // 사용자 메시지보다 앞선 턴은 인트로로 취급돼 AI 버튼이 숨는다.
      await ChatMessageRepository(db).send(sessionId: sessionId, senderType: MessageSender.user, content: '안녕');
      final turns = ChatTurnRepository(db);
      final turnId = await turns.createTurn(sessionId);
      await turns.addVersionMessages(
        sessionId: sessionId,
        turnId: turnId,
        versionIndex: 0,
        segments: MessageFormatParser.parse('@루나: 안녕하'),
        resolveCharacterId: (_) => characterId,
      );
      return sessionId;
    }))!;
    await open(tester, ChatScreen(sessionId: sessionId));
    expect(find.byTooltip(l10n.chatContinueTooltip), findsOneWidget);

    Future<void> openMenu(String item) async {
      tester.state<ScaffoldState>(find.byType(Scaffold).last).openEndDrawer();
      await settle(tester);
      await scrollTo(tester, find.text(item));
      await tap(tester, find.text(item));
    }

    await openMenu(l10n.chatDrawerAuthorNoteTitle);
    await tester.enterText(find.byType(TextField).hitTestable().first, '비 오는 밤');
    await tap(tester, find.text(l10n.chatSheetSaveButton));
    expect((await tester.runAsync(() => sessions.getById(sessionId)))!.authorNote, '비 오는 밤');

    await openMenu(l10n.chatDrawerMemoryTitle);
    await tester.enterText(find.byType(TextField).hitTestable().first, '직접 쓴 기억');
    await tap(tester, find.text(l10n.chatSheetSaveButton));
    final memory = await tester.runAsync(() => db.select(db.chatMemorySummaries).getSingle());
    expect(memory!.pinnedText, '직접 쓴 기억');

    await openMenu(l10n.chatDrawerExportTitle);
    expect(find.text(l10n.chatExportJsonlOption), findsOneWidget);
    await close(tester);
  });
}
