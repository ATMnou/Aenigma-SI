import 'dart:convert';
import 'dart:io';

import 'package:desktop_webview_window/desktop_webview_window.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/explore/site_character_extractor.dart';

/// 탐색·복제 기능의 실제 WebView2 런타임 검증.
///
/// `microzed.exe --webview-selftest <url>` 로 실행하면, 앱과 동일한 조건(새 웹뷰
/// 프로필, 같은 추출 스크립트, 같은 파서)으로 페이지를 열어 복제 결과를
/// build/webview_selftest_result.json 에 기록하고 종료한다.
class WebViewSelfTest {
  static const extractJs =
      '(function(){var s="";var n=document.querySelectorAll("script");'
      'for(var i=0;i<n.length;i++){s+=n[i].textContent+"\\n";}'
      'return JSON.stringify({url:location.href,title:document.title,source:s});})()';

  static Future<void> run(String targetUrl, {String? profileDirOverride}) async {
    final result = <String, dynamic>{
      'url': targetUrl,
      'startedAt': DateTime.now().toIso8601String(),
    };
    Webview? webview;
    try {
      if (!await WebviewWindow.isWebviewAvailable()) {
        throw 'WebView2 runtime unavailable';
      }
      final supportDir = await getApplicationSupportDirectory();
      // 기본은 항상 새 세션(첫 방문 상태 재현). profileDirOverride를 주면 앱의
      // 실제 세션(쿠키·로그인 포함)으로 재현한다.
      final profileDir = profileDirOverride ?? p.join(supportDir.path, 'selftest_webview2');
      if (profileDirOverride == null && Directory(profileDir).existsSync()) {
        Directory(profileDir).deleteSync(recursive: true);
      }
      webview = await WebviewWindow.create(
        configuration: CreateConfiguration(
          windowHeight: 820,
          windowWidth: 460,
          userDataFolderWindows: profileDir,
          // 콘솔에서 도는 검증이라 창을 숨기고 진행.
          openHidden: true,
        ),
      );
      webview.launch(targetUrl);

      // 페이지 로드 + 하이드레이션 대기: 플롯 데이터 표식이 보이면 성공으로 본다.
      var ready = false;
      for (var i = 0; i < 30; i++) {
        await Future<void>.delayed(const Duration(seconds: 1));
        final state = await webview.evaluateJavaScript(
          '(function(){return JSON.stringify({readyState:document.readyState,'
          'hasContext:document.body.innerHTML.indexOf("@context")>=0});})()',
        );
        if (state != null && state.contains('"readyState":"complete"')) {
          // complete 이후에도 하이드레이션 여유를 준다.
          if (i >= 5) {
            ready = true;
            break;
          }
        }
      }
      result['pageReady'] = ready;
      await Future<void>.delayed(const Duration(seconds: 3));

      final raw = await webview.evaluateJavaScript(extractJs);
      var text = raw ?? '';
      if (text.startsWith('"')) {
        try {
          final decoded = jsonDecode(text);
          if (decoded is String) text = decoded;
        } catch (_) {}
      }
      Map<String, dynamic> extracted;
      try {
        extracted = jsonDecode(text) as Map<String, dynamic>;
      } catch (e) {
        result['extractError'] = e.toString();
        result['rawHead'] = text.substring(0, text.length.clamp(0, 300));
        throw 'extract failed';
      }
      final url = (extracted['url'] ?? '').toString();
      final title = (extracted['title'] ?? '').toString();
      final source = (extracted['source'] ?? '').toString();
      result['landedUrl'] = url;
      result['pageTitle'] = title;
      result['sourceLength'] = source.length;
      // 원인 추적용 원본 저장.
      try {
        File('build/selftest_source.txt').writeAsStringSync(
          'URL: $url\nTITLE: $title\n\n$source',
          flush: true,
        );
      } catch (_) {}

      final draft = SiteCharacterExtractor.parse(url: url, pageSource: source);
      result['parsedName'] = draft?.name;
      result['parsedCreator'] = draft?.creatorName;
      result['parsedDescriptionLength'] = draft?.description.length;
      final firstMessage = draft?.firstMessage ?? '';
      result['parsedFirstMessageHead'] =
          firstMessage.isEmpty ? '' : firstMessage.substring(0, firstMessage.length.clamp(0, 80));
      result['parsedTags'] = draft?.tags;
      result['parsedAvatarUrl'] = draft?.avatarUrl;
      result['importable'] = draft?.importable;
    } catch (e) {
      result['error'] = e.toString();
    } finally {
      try {
        webview?.close();
      } catch (_) {}
      final outFile = File('build/webview_selftest_result.json');
      outFile.createSync(recursive: true);
      outFile.writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(result),
        flush: true,
      );
      exit(0);
    }
  }
}
