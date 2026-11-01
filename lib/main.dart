import 'package:desktop_webview_window/desktop_webview_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/chat_image_preferences.dart';
import 'data/db/database.dart';
import 'data/db/seed.dart';
import 'data/theme/palette_controller.dart';
import 'data/theme/palette_scope.dart';
import 'dev/webview_selftest.dart';
import 'l10n/app_localizations.dart';
import 'l10n/locale_controller.dart';
import 'screens/home_screen.dart';

final localeController = LocaleController();
final chatImagePreferences = ChatImagePreferences();
final paletteController = PaletteController();

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  // desktop_webview_window: 웹뷰 창 프로세스(web_view_title_bar args)면 타이틀바만
  // 띄우고 이른 종료. 일반 실행일 때도 이 호출이 타이틀바 초기화 플래그를 세워서
  // 웹뷰 창에 뒤로가기/새로고침/닫기 버튼이 생긴다(README 권장 방식).
  if (runWebViewTitleBarWidget(args)) return;

  // 복제 기능의 실제 웹뷰 런타임 검증: microzed.exe --webview-selftest <url>
  final selfTestIndex = args.indexOf('--webview-selftest');
  if (selfTestIndex >= 0 && args.length > selfTestIndex + 1) {
    await WebViewSelfTest.run(
      args[selfTestIndex + 1],
      profileDirOverride: args.length > selfTestIndex + 2 ? args[selfTestIndex + 2] : null,
    );
    return;
  }

  await seedIfEmpty(AppDatabase.instance);
  await localeController.load();
  await chatImagePreferences.load();
  await paletteController.load();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    paletteController.updatePlatformBrightness(
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    paletteController.updatePlatformBrightness(
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: localeController,
      builder: (context, locale, _) {
        return ListenableBuilder(
          listenable: paletteController,
          builder: (context, _) {
            final theme = paletteController.active.toThemeData();
            return MaterialApp(
              title: 'Ænigma SI',
              debugShowCheckedModeBanner: false,
              locale: locale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              themeMode: ThemeMode.light,
              theme: theme,
              darkTheme: theme,
              builder: (context, child) => PaletteScope(child: child!),
              home: const HomeScreen(),
            );
          },
        );
      },
    );
  }
}
