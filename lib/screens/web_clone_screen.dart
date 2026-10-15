import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:desktop_webview_window/desktop_webview_window.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../data/db/database.dart';
import '../data/explore/site_character_extractor.dart';
import '../data/import/character_card_parser.dart';
import '../data/import/plot_import_service.dart';
import '../data/theme/color_palette.dart';
import '../data/theme/palette_scope.dart';
import '../l10n/app_localizations.dart';
import 'import_flow.dart';

enum WebCloneProvider { janitorAi, zeta }

/// 네이티브 웹뷰로 JanitorAI / Zeta를 띄우고, 캐릭터(플롯) 페이지에서
/// 공개된 텍스트를 한 번에 복제해 오는 화면.
///
/// - Android/iOS: [webview_flutter] 임베디드 웹뷰 + 복제 버튼.
/// - Windows: [desktop_webview_window] 별도 창. 문서 생성마다 복제 버튼을 주입하고,
///   버튼 클릭(web message)으로 복제를 시작한다.
/// 페이지 파싱 자체는 [SiteCharacterExtractor](순수 Dart)가 맡는다.
class WebCloneScreen extends StatefulWidget {
  const WebCloneScreen({super.key, required this.provider});

  final WebCloneProvider provider;

  @override
  State<WebCloneScreen> createState() => _WebCloneScreenState();
}

class _WebCloneScreenState extends State<WebCloneScreen> {
  static const _startUrls = {
    WebCloneProvider.janitorAi: 'https://janitorai.com/',
    WebCloneProvider.zeta: 'https://zeta-ai.io/ko',
  };

  /// 웹뷰의 모든 `<script>` 내용과 현재 URL을 Dart로 가져오는 스크립트.
  static const _extractJs =
      '(function(){var s="";var n=document.querySelectorAll("script");'
      'for(var i=0;i<n.length;i++){s+=n[i].textContent+"\\n";}'
      'return JSON.stringify({url:location.href,source:s});})()';

  bool _cloning = false;

  ColorPalette get _p => PaletteScope.of(context);

  bool get _isWindows => Platform.isWindows;
  bool get _isMobile => Platform.isAndroid || Platform.isIOS;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = widget.provider == WebCloneProvider.janitorAi
        ? 'JanitorAI'
        : l10n.exploreCloneZetaTitle;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: _p.textPrimary, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(title, style: TextStyle(color: _p.textPrimary, fontSize: 17, fontWeight: FontWeight.w600)),
      ),
      body: _isMobile
          ? _MobileCloneView(
              startUrl: _startUrls[widget.provider]!,
              cloning: _cloning,
              cloneLabel: l10n.exploreCloneFab,
              onClone: _cloneFromMobile,
            )
          : _isWindows
              ? _WindowsCloneView(
                  startUrl: _startUrls[widget.provider]!,
                  onClone: _cloneFromWindows,
                )
              : Center(
                  child: Text(
                    l10n.exploreWebCloneUnsupportedPlatform,
                    style: TextStyle(color: _p.textSecondary, fontSize: 13),
                  ),
                ),
    );
  }

  /// 모바일 웹뷰에서 복제 버튼을 눌렀을 때.
  Future<void> _cloneFromMobile(Object? jsResult) async {
    final parsed = _parseExtractResult(jsResult);
    if (parsed == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.exploreCloneFailed)),
        );
      }
      return;
    }
    await _runClonePipeline(parsed.url, parsed.source);
  }

  /// Windows 웹뷰 창의 복제 버튼(web message)을 눌렀을 때.
  Future<void> _cloneFromWindows(Webview webview) async {
    if (_cloning) return;
    final String? result;
    try {
      result = await webview.evaluateJavaScript(_extractJs);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.exploreCloneFailed)),
        );
      }
      return;
    }
    final parsed = _parseExtractResult(result);
    if (parsed == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.exploreCloneFailed)),
        );
      }
      return;
    }
    // 파이프라인(안내/가져오기 시트)은 앱 창에서 진행되므로 웹뷰 창을 잠시 가린다.
    webview.setWebviewWindowVisibility(false);
    try {
      final imported = await _runClonePipeline(parsed.url, parsed.source);
      if (imported) {
        webview.close();
      }
    } finally {
      try {
        webview.setWebviewWindowVisibility(true);
      } catch (_) {
        // 이미 닫혔으면 무시.
      }
    }
  }

  /// 공용 복제 파이프라인. true면 가져오기까지 완료했다.
  Future<bool> _runClonePipeline(String url, String pageSource) async {
    if (_cloning) return false;
    final l10n = AppLocalizations.of(context)!;
    if (!mounted) return false;
    if (!SiteCharacterExtractor.isSupportedDetailPage(url)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.exploreCloneNotCharacterPage)),
      );
      return false;
    }
    setState(() => _cloning = true);
    try {
      var source = pageSource;
      // 제타는 SPA로 프로필에 들어가면 DOM 스크립트에 플롯 데이터가 남지 않는다.
      // 같은 URL의 SSR HTML(항상 데이터를 서버렌더링함)을 직접 내려받아 합쳐 파싱한다.
      if (widget.provider == WebCloneProvider.zeta) {
        final ssr = await _fetchSsrHtml(url);
        if (ssr != null) source = '$source\n$ssr';
      }
      final draft = SiteCharacterExtractor.parse(url: url, pageSource: source);
      if (!mounted) return false;
      if (draft == null || draft.name.trim().isEmpty) {
        // 실패 원인 추적: 실제로 파싱에 쓴 페이지의 상태를 기록한다.
        final summary = SiteCharacterExtractor.diagnoseSource(source);
        await _saveDiagnostics(url, source, summary);
        if (!mounted) return false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.exploreCloneFailed}\n$url\n$summary'),
            duration: const Duration(seconds: 8),
          ),
        );
        return false;
      }
      if (draft.hiddenDefinition) {
        await _showInfoDialog(
          title: l10n.exploreClonePreviewTitle,
          body: l10n.exploreCloneJanitorHidden,
        );
        return false;
      }
      if (draft.needsLogin) {
        await _showInfoDialog(
          title: l10n.exploreClonePreviewTitle,
          body: l10n.exploreCloneJanitorLoginRequired,
        );
        return false;
      }
      if (widget.provider == WebCloneProvider.zeta) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: _p.surface,
            title: Text(l10n.exploreCloneZetaNoticeTitle, style: TextStyle(color: _p.textPrimary)),
            content: Text(l10n.exploreCloneZetaNoticeBody, style: TextStyle(color: _p.textSecondary)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.commonCancel, style: TextStyle(color: _p.textMuted)),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l10n.exploreCloneZetaProceed, style: TextStyle(color: _p.primary)),
              ),
            ],
          ),
        );
        if (proceed != true || !mounted) return false;
      }

      final confirmed = await _showPreviewDialog(draft);
      if (confirmed != true || !mounted) return false;

      final imported = widget.provider == WebCloneProvider.zeta
          ? await _importZetaMultiCharacter(draft)
          : await _importSingleCard(draft);
      return imported;
    } finally {
      if (mounted) setState(() => _cloning = false);
    }
  }

  Future<void> _showInfoDialog({required String title, required String body}) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _p.surface,
        title: Text(title, style: TextStyle(color: _p.textPrimary)),
        content: Text(body, style: TextStyle(color: _p.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel, style: TextStyle(color: _p.textMuted)),
          ),
        ],
      ),
    );
  }

  /// 가져오기 전 초안(이름/제작자/설명 분량)을 보여주고 확인받는다.
  Future<bool?> _showPreviewDialog(SiteCharacterDraft draft) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _p.surface,
        title: Text(l10n.exploreClonePreviewTitle, style: TextStyle(color: _p.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _previewRow(l10n.exploreClonePreviewNameLabel, draft.name),
            if (draft.creatorName.isNotEmpty)
              _previewRow(l10n.exploreClonePreviewCreatorLabel, draft.creatorName),
            _previewRow(
              l10n.exploreClonePreviewDescriptionLabel,
              draft.description.isEmpty
                  ? '-'
                  : (draft.description.length > 160
                      ? '${draft.description.substring(0, 160)}...'
                      : draft.description),
            ),
            if (draft.characters.length > 1)
              _previewRow(
                l10n.exploreClonePreviewCharactersLabel,
                draft.characters.map((c) => c.name).join(', '),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel, style: TextStyle(color: _p.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.createTabImportConfirmButton, style: TextStyle(color: _p.primary)),
          ),
        ],
      ),
    );
  }

  Widget _previewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Text(label, style: TextStyle(color: _p.textFaint, fontSize: 12.5)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: _p.textPrimary, fontSize: 13),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Future<ParsedCharacterCard> _toCard(SiteCharacterDraft draft) async {
    Uint8List? avatarBytes;
    if (draft.avatarUrl.isNotEmpty) {
      avatarBytes = await _downloadAvatar(draft.avatarUrl);
    }
    return ParsedCharacterCard(
      name: draft.name,
      description: draft.description,
      personality: draft.personality,
      scenario: draft.scenario,
      firstMessage: draft.firstMessage,
      alternateGreetings: draft.alternateGreetings,
      exampleDialogue: draft.exampleDialogue,
      creatorNotes: draft.creatorName.isEmpty ? '' : 'by ${draft.creatorName}',
      tags: draft.tags,
      avatarBytes: avatarBytes,
    );
  }

  Future<Uint8List?> _downloadAvatar(String url) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: const {'User-Agent': 'Mozilla/5.0 (compatible; MicroZed/1.0)'},
      );
      if (response.statusCode != 200) return null;
      return response.bodyBytes;
    } catch (_) {
      return null;
    }
  }

  /// 제타 SSR HTML 내려받기. SPA 내비게이션 후 DOM에 데이터가 없을 때의 보강용.
  Future<String?> _fetchSsrHtml(String url) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: const {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36',
          'Accept': 'text/html,application/xhtml+xml',
        },
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) return null;
      return response.body;
    } catch (_) {
      return null;
    }
  }

  /// JanitorAI 등 단일 캐릭터는 기존 카드 흐름으로 가져온다.
  Future<bool> _importSingleCard(SiteCharacterDraft draft) async {
    final card = await _toCard(draft);
    if (!mounted) return false;
    try {
      await runCardImportFlow(context, card);
    } catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.createTabImportFailureMessage(e))),
      );
      return false;
    }
    return true;
  }

  /// 제타 플롯은 캐릭터들 + 인트로 버전을 앱 구조에 맞게 나눠 담는다.
  /// 아바타/커버 이미지는 실패해도 가져오기를 계속한다.
  Future<bool> _importZetaMultiCharacter(SiteCharacterDraft draft) async {
    final l10n = AppLocalizations.of(context)!;
    // 아바타는 앞쪽 캐릭터 몇 개만 받는다(전부 받으면 느리다).
    final avatars = <Uint8List?>[];
    for (var i = 0; i < draft.characters.length && i < 8; i++) {
      final url = draft.characters[i].imageUrl;
      avatars.add(url.isEmpty ? null : await _downloadAvatar(url));
    }
    final coverBytes = draft.avatarUrl.isEmpty ? null : await _downloadAvatar(draft.avatarUrl);

    final characters = <ImportedCharacter>[];
    for (var i = 0; i < draft.characters.length; i++) {
      final c = draft.characters[i];
      characters.add(ImportedCharacter(
        name: c.name,
        description: c.description,
        avatarBytes: i < avatars.length ? avatars[i] : null,
      ));
    }

    final introVersions = <ImportedIntroVersion>[];
    for (final version in draft.introVersions) {
      introVersions.add([
        for (final message in version)
          ImportedIntroLine(
            content: message.content,
            isNarrator: message.isNarrator,
            characterName: message.senderName,
          ),
      ]);
    }

    if (!mounted) return false;
    try {
      return await runMultiCharacterImportFlow(
        context,
        PlotImportService(AppDatabase.instance),
        title: draft.name,
        description: draft.description,
        creatorNotes: draft.creatorName.isEmpty ? '' : 'by ${draft.creatorName}',
        hashtags: draft.tags,
        coverBytes: coverBytes ?? (avatars.isNotEmpty ? avatars.first : null),
        characters: characters,
        introVersions: introVersions,
      );
    } catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.createTabImportFailureMessage(e))),
      );
      return false;
    }
  }

  /// 복제 실패 시 웹뷰가 실제로 본 페이지 원본을 앱 데이터 폴더에 남긴다.
  Future<void> _saveDiagnostics(String url, String source, String summary) async {
    try {
      final dir = await getApplicationSupportDirectory();
      final file = File(p.join(dir.path, 'clone_debug.txt'));
      await file.writeAsString(
        '[${DateTime.now().toIso8601String()}] $summary\n'
        'URL: $url\n\n'
        '$source\n\n',
        mode: FileMode.append,
        flush: true,
      );
    } catch (_) {
      // 진단 저장 실패는 무시.
    }
  }

  /// 웹뷰 브리지 결과를 url/source로. Android는 반환 문자열을 한 번 더 JSON 인코딩해
  /// 오므로(`"{\"url\":...}"`) 겉 따옴표를 벗겨야 한다.
  ({String url, String source})? _parseExtractResult(Object? result) {
    var text = result?.toString() ?? '';
    if (text.isEmpty) return null;
    if (text.startsWith('"')) {
      try {
        final decoded = jsonDecode(text);
        if (decoded is String) text = decoded;
      } catch (_) {}
    }
    try {
      final map = jsonDecode(text);
      if (map is Map<String, dynamic>) {
        return (url: (map['url'] ?? '').toString(), source: (map['source'] ?? '').toString());
      }
    } catch (_) {}
    return null;
  }
}


/// Android/iOS 임베디드 웹뷰.
class _MobileCloneView extends StatefulWidget {
  const _MobileCloneView({
    required this.startUrl,
    required this.cloning,
    required this.cloneLabel,
    required this.onClone,
  });

  final String startUrl;
  final bool cloning;
  final String cloneLabel;
  final Future<void> Function(Object? jsResult) onClone;

  @override
  State<_MobileCloneView> createState() => _MobileCloneViewState();
}

class _MobileCloneViewState extends State<_MobileCloneView> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (url) {}))
      ..loadRequest(Uri.parse(widget.startUrl));
  }

  Future<void> _clone() async {
    try {
      final result = await _controller.runJavaScriptReturningResult(_extractJsForPlatform);
      await widget.onClone(result);
    } catch (_) {
      // 페이지가 아직 준비 안 됐으면 무시.
    }
  }

  static const _extractJsForPlatform =
      '(function(){var s="";var n=document.querySelectorAll("script");'
      'for(var i=0;i<n.length;i++){s+=n[i].textContent+"\\n";}'
      'return JSON.stringify({url:location.href,source:s});})()';

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        Positioned(
          left: 0,
          right: 0,
          bottom: 16,
          child: Center(
            child: FloatingActionButton.extended(
              heroTag: 'webCloneFab',
              onPressed: widget.cloning ? null : _clone,
              backgroundColor: p.primary,
              foregroundColor: p.onPrimary,
              icon: widget.cloning
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: p.onPrimary),
                    )
                  : const Icon(Icons.content_copy, size: 18),
              label: Text(widget.cloneLabel),
            ),
          ),
        ),
      ],
    );
  }
}

/// Windows 별도 창 웹뷰(desktop_webview_window). 문서 생성마다 복제 버튼을 심고,
/// 클릭 메시지가 오면 [widget.onClone]으로 페이지 소스를 넘긴다.
class _WindowsCloneView extends StatefulWidget {
  const _WindowsCloneView({required this.startUrl, required this.onClone});

  final String startUrl;
  final Future<void> Function(Webview webview) onClone;

  @override
  State<_WindowsCloneView> createState() => _WindowsCloneViewState();
}

class _WindowsCloneViewState extends State<_WindowsCloneView> {
  Webview? _webview;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    try {
      if (!await WebviewWindow.isWebviewAvailable()) {
        if (mounted) setState(() => _error = 'WebView2 Runtime not found');
        return;
      }
      final supportDir = await getApplicationSupportDirectory();
      if (!mounted) return;
      final webview = await WebviewWindow.create(
        configuration: CreateConfiguration(
          windowHeight: 820,
          windowWidth: 460,
          title: 'JanitorAI / Zeta',
          // 읽기 전용 설치 경로 크래시를 피하고, 재실행에도 로그인이 유지되도록
          // 앱 데이터 폴더를 쓴다.
          userDataFolderWindows: p.join(supportDir.path, 'WebView2'),
        ),
      );
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      webview.addScriptToExecuteOnDocumentCreated(_cloneButtonJs(l10n.exploreCloneWindowsButton));
      webview.addOnWebMessageReceivedCallback((message) {
        if (message.replaceAll('"', '').trim() == 'microzed-clone') {
          // 창이 닫힌 뒤 늦게 도착한 클릭 등에서 PlatformException이 날 수 있으니
          // 여기서 삼킨다(미처리 비동기 예외로 앱 로그를 더럽히지 않게).
          widget.onClone(webview).catchError((_) {});
        }
      });
      webview.launch(widget.startUrl);
      if (mounted) setState(() => _webview = webview);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  static String _cloneButtonJs(String label) {
    final safeLabel = label.replaceAll("'", r"\'");
    return '''
(function(){
  if (window.__microzedCloneInjected) { return; }
  window.__microzedCloneInjected = true;
  function make(){
    if (!document.body) { setTimeout(make, 500); return; }
    if (document.getElementById('microzed-clone-btn')) { return; }
    var b = document.createElement('button');
    b.id = 'microzed-clone-btn';
    b.textContent = '$safeLabel';
    b.style.cssText = 'position:fixed;right:14px;bottom:18px;z-index:2147483647;padding:12px 18px;background:#7C5CFF;color:#fff;border:none;border-radius:24px;font-size:14px;font-weight:600;box-shadow:0 4px 14px rgba(0,0,0,.4);cursor:pointer;';
    b.addEventListener('click', function(){
      try { window.chrome.webview.postMessage('microzed-clone'); } catch (e) {}
    });
    document.body.appendChild(b);
  }
  make();
  // SPA 라우팅 중 body가 다시 그려지면 버튼이 지워질 수 있으니 주기적으로 되살린다.
  setInterval(function(){ if (!document.getElementById('microzed-clone-btn')) make(); }, 1500);
})();''';
  }

  @override
  void dispose() {
    _webview?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    if (_error != null) {
      return Center(
        child: Text(
          l10n.createTabImportFailureMessage(_error ?? 'error'),
          style: TextStyle(color: p.textSecondary, fontSize: 13),
          textAlign: TextAlign.center,
        ),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.open_in_new, color: p.textSecondary, size: 32),
            const SizedBox(height: 12),
            Text(
              l10n.exploreCloneWindowsHint,
              style: TextStyle(color: p.textSecondary, fontSize: 13.5, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: p.primary),
            ),
          ],
        ),
      ),
    );
  }
}
