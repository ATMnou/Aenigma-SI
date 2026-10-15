import 'dart:convert';

/// 복제 대상 캐릭터 한 명(제타 다중 캐릭터 플롯의 character[] 항목).
class SiteCharacterInfo {
  const SiteCharacterInfo({
    required this.name,
    this.description = '',
    this.imageUrl = '',
  });

  final String name;
  final String description;
  final String imageUrl;
}

/// 인트로(오프닝) 대사 한 줄. 제타 인트로는 내레이션과 캐릭터 발화가 섞여 있다.
class SiteIntroMessage {
  const SiteIntroMessage({
    required this.isNarrator,
    required this.senderName,
    required this.content,
  });

  final bool isNarrator;

  /// 캐릭터 발화일 때 화자 표기(플롯 캐릭터 이름과 매칭을 시도한다).
  final String senderName;
  final String content;
}

/// 웹뷰 복제로 뽑아낸 캐릭터 초안. 아직 카드로 변환되지 않은 상태(아바타 URL만 있음).
class SiteCharacterDraft {
  const SiteCharacterDraft({
    required this.name,
    this.description = '',
    this.personality = '',
    this.scenario = '',
    this.firstMessage = '',
    this.alternateGreetings = const [],
    this.exampleDialogue = '',
    this.creatorName = '',
    this.tags = const [],
    this.avatarUrl = '',
    this.characters = const [],
    this.introVersions = const [],
    this.hiddenDefinition = false,
    this.needsLogin = false,
  });

  final String name;
  final String description;
  final String personality;
  final String scenario;
  final String firstMessage;
  final List<String> alternateGreetings;
  final String exampleDialogue;
  final String creatorName;
  final List<String> tags;
  final String avatarUrl;

  /// 플롯을 이루는 캐릭터들. JanitorAI는 단일 캐릭터(자기 자신 1명), 제타는
  /// JSON-LD의 character[] 그대로다.
  final List<SiteCharacterInfo> characters;

  /// 인트로 버전별 대사 목록. 첫 버전이 기본 인트로, 나머지가 대안 오프닝이다.
  final List<List<SiteIntroMessage>> introVersions;

  /// JanitorAI 전용: 제작자가 정의를 비공개로 숨긴 봇인지(`showdefinition: false`).
  final bool hiddenDefinition;

  /// JanitorAI 전용: 정의가 공개 설정인데 페이지 데이터엔 정의가 없는 상태.
  /// 로그인 안 한 세션에서 항상 그렇다 — 로그인을 안내해야 한다.
  final bool needsLogin;

  bool get importable => name.isNotEmpty && !hiddenDefinition && !needsLogin;
}

/// 웹뷰로 열어둔 JanitorAI / Zeta 캐릭터 페이지에서 공개된 캐릭터 데이터를 뽑아낸다.
///
/// 웹뷰는 페이지의 `<script>` 내용 전부와 현재 URL만 Dart로 넘긴다. 실제 파싱은
/// 전부 여기서(순수 Dart) 이뤄지므로 단위 테스트가 가능하다.
///
/// 사이트별 전략:
/// - **JanitorAI**: 캐릭터 REST API(`/hampter/characters/{id}`)는 정의를 항상 null로
///   주고, 정의 본문은 로그인 세션의 페이지 HTML에 임베디드된 JSON으로만 제공된다
///   (일반/이스케이프 두 형태가 섞여 있다). `showdefinition` 플래그로 비공개 봇을 판별한다.
/// - **Zeta**: 프로필 페이지에 JSON-LD(`application/ld+json`)로 플롯/캐릭터 구조가
///   서버 렌더링되고, 인트로 메시지는 한 번 이스케이프된 형태(`\"intros\":[...]`)로
///   스크립트에 박혀 있다.
class SiteCharacterExtractor {
  /// 지원 사이트가 아니면 null.
  static SiteCharacterDraft? parse({required String url, required String pageSource}) {
    final host = Uri.tryParse(url)?.host ?? '';
    if (host.endsWith('janitorai.com')) {
      return _JanitorAiParser.parse(pageSource, url);
    }
    if (host.endsWith('zeta-ai.io')) {
      return _ZetaParser.parse(pageSource);
    }
    return null;
  }

  /// URL이 복제 대상 페이지(캐릭터/플롯 상세)인지. 상세 페이지가 아니면 버튼을 막는다.
  ///
  /// 제타는 플롯 경로의 하위 페이지(채팅 화면 등)에도 `/plots/{uuid}`가 URL에 남는데,
  /// 거긴 플롯 데이터가 서버 렌더링되지 않아서 프로필 페이지만 받는다.
  static bool isSupportedDetailPage(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    final path = uri.path;
    final uuid =
        RegExp(r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}');
    if (uri.host.endsWith('janitorai.com')) {
      return path.startsWith('/characters/') && uuid.hasMatch(path);
    }
    if (uri.host.endsWith('zeta-ai.io')) {
      return path.contains('/plots/') && uuid.hasMatch(path) && path.endsWith('/profile');
    }
    return false;
  }

  /// 복제 실패 원인 파악용 한 줄 요약. 페이지에 JSON-LD 블롭이 뭐가 있는지, 인트로
  /// 페이로드가 있는지 알려준다.
  static String diagnoseSource(String source) {
    final blobs = <String>[];
    var searchFrom = 0;
    while (blobs.length < 5) {
      final at = source.indexOf('{"@context":', searchFrom);
      if (at < 0) break;
      searchFrom = at + 1;
      final close = _PageParser._matchBracket(source, at, escapedQuotes: false);
      if (close < 0) continue;
      try {
        final decoded = jsonDecode(source.substring(at, close + 1));
        if (decoded is Map) {
          blobs.add('${decoded['@type'] ?? '?'}/${decoded['name'] ?? '?'}');
        }
      } catch (_) {
        blobs.add('?');
      }
    }
    return 'len=${source.length} blobs=[$blobs] '
        'intros=${source.contains(r'\"intros\":[')} '
        'longDesc=${source.contains('longDescription')}';
  }
}

abstract class _PageParser {
  /// 페이지의 `<script>` 텍스트에서 `"key":"value"`와 `\"key\":\"value\"` 두 형태를
  /// 모두 찾는다. 값은 JSON 문자열 리터럴이므로 jsonDecode로 되돌린다.
  ///
  /// 값 부분은 탐욕적이지 않게(lazy) 뽑아 다음 필드까지 삼키지 않는다. 이스케이프된
  /// 형태는 JSON-in-JSON이라 디코딩을 두 번 거쳐야 실제 개행(`\\n` → 줄바꿈)이 살아난다.
  static String? extractString(String src, String key) {
    final patterns = [
      RegExp('"$key":"((?:[^"\\\\]|\\\\.)*?)"', dotAll: true),
      RegExp(r'\\"' + key + r'\\":\\"((?:[^"\\]|\\.)*?)\\"', dotAll: true),
    ];
    for (var i = 0; i < patterns.length; i++) {
      final match = patterns[i].firstMatch(src);
      if (match == null) continue;
      final String once;
      try {
        once = jsonDecode('"${match.group(1)}"') as String;
      } catch (_) {
        continue;
      }
      if (i == 0) return once;
      // 이스케이프 형태: 두 번째 디코딩. 값에 들어 있는 실제 따옴표는 먼저 이스케이프한다.
      try {
        return jsonDecode('"${once.replaceAll('"', r'\"')}"') as String;
      } catch (_) {
        return once;
      }
    }
    return null;
  }

  /// `"key":true|false` / `\"key\":true|false` 형태의 불리언 값.
  static bool? extractBool(String src, String key) {
    final patterns = [
      RegExp('"$key":(true|false)'),
      RegExp(r'\\"' + key + r'\\":(true|false)'),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(src);
      if (match != null) {
        return match.group(1) == 'true';
      }
    }
    return null;
  }

  /// 문자열 배열 값(`"tags":["a","b"]`). 이스케이프된 형태는 디코딩을 한 번 더 거친다.
  static List<String> extractStringList(String src, String key) {
    final prefixes = ['"$key":', '\\"$key\\":'];
    for (var i = 0; i < prefixes.length; i++) {
      final prefix = prefixes[i];
      final start = src.indexOf(prefix);
      if (start < 0) continue;
      // 키 바로 뒤에 `[`가 이어질 때만 배열로 본다. 값이 null/문자열인 키에서 앞으로
      // 멀리 건너가 엉뚱한 배열을 가져오는 일을 막는다.
      var openOffset = start + prefix.length;
      while (openOffset < src.length && src[openOffset] == ' ') {
        openOffset++;
      }
      if (openOffset >= src.length || src[openOffset] != '[') continue;
      final escapedQuotes = i == 1;
      final end = _matchBracket(src, openOffset, escapedQuotes: escapedQuotes);
      if (end < 0) continue;
      final raw = src.substring(openOffset, end + 1);
      if (!escapedQuotes) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is List) return _stringsOf(decoded);
        } catch (_) {}
      }
      try {
        final unescaped = jsonDecode('"$raw"');
        if (unescaped is String) {
          final inner = jsonDecode(unescaped);
          if (inner is List) return _stringsOf(inner);
        }
      } catch (_) {}
    }
    return [];
  }

  static List<String> _stringsOf(List list) => list
      .map((e) {
        if (e is String) return e;
        if (e is Map) {
          // JanitorAI의 tags는 {name, slug, ...} 객체 배열이다.
          final name = e['name'] ?? e['slug'];
          if (name != null) return name.toString();
        }
        return e.toString();
      })
      .where((s) => s.trim().isNotEmpty)
      .toList();

  /// [open] 위치의 `[`(또는 `{`)에 맞는 닫는 괄호 인덱스.
  ///
  /// [escapedQuotes]가 false면 일반 JSON으로 가정하고 `"`가 문자열 경계, `\`가
  /// 이스케이프 문자다. true면 원문이 한 번 이스케이프된 JSON 문자열 형태(`\"`가
  /// 경계)로 가정한다.
  static int _matchBracket(String src, int open, {required bool escapedQuotes}) {
    final openCh = src[open];
    final closeCh = openCh == '[' ? ']' : openCh == '{' ? '}' : '';
    if (closeCh.isEmpty) return -1;
    var depth = 0;
    var inString = false;
    for (var i = open; i < src.length; i++) {
      final ch = src[i];
      if (escapedQuotes) {
        // \" 쌍이 문자열 경계. (\\" — 디코딩되면 문자 안의 \" — 은 흔치 않아 무시.)
        if (ch == '\\' && i + 1 < src.length && src[i + 1] == '"') {
          inString = !inString;
          i++;
          continue;
        }
      } else {
        if (ch == '\\') {
          i++;
          continue;
        }
        if (ch == '"') inString = !inString;
      }
      if (inString) continue;
      if (ch == openCh) depth++;
      if (ch == closeCh) {
        depth--;
        if (depth == 0) return i;
      }
    }
    return -1;
  }

  /// HTML을 읽기 좋은 평문으로. JAI 설명란이 HTML로 오기 때문에 필요하다.
  static String htmlToText(String html) {
    var text = html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</(p|div|li|h[1-6])>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<(b|strong|i|em|span|a|ul|ol|li|p|div|h[1-6])[^>]*>', caseSensitive: false), '');
    // 남은 태그 제거 + 엔티티 디코딩.
    text = text.replaceAll(RegExp(r'<[^>]+>'), '');
    const entities = {
      '&amp;': '&',
      '&lt;': '<',
      '&gt;': '>',
      '&quot;': '"',
      '&#39;': "'",
      '&apos;': "'",
      '&nbsp;': ' ',
      '&mdash;': '—',
      '&hellip;': '…',
    };
    entities.forEach((k, v) => text = text.replaceAll(k, v));
    text = text.replaceAllMapped(RegExp(r'&#(\d+);'), (m) {
      final code = int.tryParse(m.group(1)!);
      return code != null ? String.fromCharCode(code) : m.group(0)!;
    });
    // 3개 이상 연속 개행 정리.
    return text.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  }
}

class _JanitorAiParser {
  static SiteCharacterDraft? parse(String src, String url) {
    final id = RegExp(r'/characters/([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})')
        .firstMatch(url)
        ?.group(1);
    if (id == null) return null;

    // 캐릭터 JSON은 id를 기준으로 알파벳 순 필드가 나열된다(avatar/creator_name/description은
    // id 앞쪽, name/personality/showdefinition은 뒤쪽). 다른 스크립트의 name 필드를
    // 잘못 집지 않도록 id 주변 창으로 좁혀서 찾는다.
    final idAt = src.indexOf(id);
    final window = idAt < 0
        ? src
        : src.substring(
            (idAt - 30000).clamp(0, src.length),
            (idAt + 150000).clamp(0, src.length),
          );

    String? field(String key) => _PageParser.extractString(window, key);
    final avatarFile = field('avatar');

    final name = (field('name') ?? '').trim();
    final description = field('description');
    final personality = field('personality');
    final scenario = field('scenario');
    final firstMessage = field('first_message');
    final firstMessages = _PageParser.extractStringList(window, 'first_messages');
    final exampleDialogs = field('example_dialogs');

    // 인트로 버전: 기본 첫 메시지 + 대안 인사말들.
    final introVersions = <List<SiteIntroMessage>>[
      if (firstMessage?.isNotEmpty ?? false)
        [SiteIntroMessage(isNarrator: false, senderName: name, content: firstMessage!)],
      ...firstMessages
          .where((g) => g.trim().isNotEmpty)
          .map((g) => [SiteIntroMessage(isNarrator: false, senderName: name, content: g)]),
    ];

    final tags = _PageParser.extractStringList(window, 'tags');
    for (final t in _PageParser.extractStringList(window, 'custom_tags')) {
      if (!tags.contains(t)) tags.add(t);
    }

    final showDefinition = _PageParser.extractBool(window, 'showdefinition');
    final hasAnyDefinition =
        (personality?.isNotEmpty ?? false) ||
            (scenario?.isNotEmpty ?? false) ||
            (firstMessage?.isNotEmpty ?? false) ||
            firstMessages.isNotEmpty ||
            (exampleDialogs?.isNotEmpty ?? false);

    // showdefinition이 false면 제작자가 정의를 숨긴 것 → 복제 불가.
    // true(혹은 판별 불가)인데 정의가 하나도 없으면 로그인 세션이 아니라서
    // 페이지에 정의가 실려 있지 않은 것이다 → 로그인 안내.
    final hidden = showDefinition == false;
    final needsLogin = !hidden && !hasAnyDefinition;

    return SiteCharacterDraft(
      name: name.trim(),
      description: description == null ? '' : _PageParser.htmlToText(description),
      personality: personality ?? '',
      scenario: scenario ?? '',
      firstMessage: firstMessage ?? (firstMessages.isNotEmpty ? firstMessages.first : ''),
      alternateGreetings: firstMessages.length > 1 ? firstMessages.sublist(1) : const [],
      exampleDialogue: exampleDialogs ?? '',
      creatorName: field('creator_name') ?? '',
      tags: tags,
      avatarUrl: (avatarFile == null || avatarFile.isEmpty)
          ? ''
          : 'https://ella.janitorai.com/bot-avatars/$avatarFile?width=800',
      characters: name.trim().isEmpty
          ? const []
          : [
              SiteCharacterInfo(
                name: name.trim(),
                description: description == null ? '' : _PageParser.htmlToText(description),
              ),
            ],
      introVersions: introVersions,
      hiddenDefinition: hidden,
      needsLogin: needsLogin,
    );
  }
}

class _ZetaParser {
  static SiteCharacterDraft? parse(String src) {
    // 1) JSON-LD: 플롯 제목/태그라인/태그/작성자/캐릭터 배열(이름+설명+이미지).
    //    SSR HTML에 직접 출력된 `<script type="application/ld+json">`과, React가
    //    하이드레이션 때 렌더링한(속성은 textContent에 안 보이는) 스크립트 둘 다 커버한다.
    Map<String, dynamic>? ld = _ldJsonFromScriptTags(src) ?? _ldJsonBareBlob(src);

    // 2) 이스케이프 페이로드: 인트로 메시지와 긴 설명.
    final intros = _extractIntros(src);
    final longDescription =
        _PageParser.extractString(src, 'longDescription') ?? '';

    if (ld == null && intros.isEmpty && longDescription.isEmpty) return null;

    final characters = <SiteCharacterInfo>[];
    String avatarUrl = '';
    if (ld != null) {
      final list = ld['character'];
      if (list is List) {
        for (final c in list) {
          if (c is! Map) continue;
          final name = c['name']?.toString() ?? '';
          if (name.trim().isEmpty) continue;
          characters.add(SiteCharacterInfo(
            name: name.trim(),
            description: (c['description']?.toString() ?? '').trim(),
            imageUrl: c['image'] is String ? c['image'] as String : '',
          ));
          if (avatarUrl.isEmpty && c['image'] is String) avatarUrl = c['image'] as String;
        }
      }
      if (avatarUrl.isEmpty && ld['image'] is String) avatarUrl = ld['image'] as String;
    }

    // 캐릭터 설명은 각 캐릭터로 들어가므로 플롯 설명은 태그라인+긴 설명만 담는다.
    final tagline = (ld?['description']?.toString() ?? '');
    final description = [
      if (tagline.trim().isNotEmpty) tagline.trim(),
      if (longDescription.trim().isNotEmpty) longDescription.trim(),
    ].join('\n\n');

    final keywords = ld?['keywords'];
    final creatorHandle = ld?['author'] is Map ? (ld!['author'] as Map)['additionalName']?.toString() : null;

    return SiteCharacterDraft(
      name: (ld?['name']?.toString() ?? '').trim(),
      description: description,
      firstMessage: intros.isEmpty ? '' : intros.first.map((m) => m.content).join('\n'),
      alternateGreetings: const [],
      creatorName: creatorHandle == null ? '' : '@$creatorHandle',
      tags: keywords is List ? _PageParser._stringsOf(keywords) : const [],
      avatarUrl: avatarUrl,
      characters: characters,
      introVersions: intros,
      // 제타는 비공개 여부를 앱이 확정 판단할 수 없으므로 안내문에 맡긴다(숨김 아님으로 취급).
      hiddenDefinition: false,
      needsLogin: false,
    );
  }

  /// SSR HTML에 `<script type="application/ld+json">`로 박힌 경우.
  static Map<String, dynamic>? _ldJsonFromScriptTags(String src) {
    for (final match in RegExp(
      '<script type="application/ld\\+json"[^>]*>([\\s\\S]*?)</script>',
      caseSensitive: false,
    ).allMatches(src)) {
      try {
        final decoded = jsonDecode(match.group(1)!);
        if (decoded is Map<String, dynamic> && _looksLikePlotSchema(decoded)) {
          return decoded;
        }
      } catch (_) {
        continue;
      }
    }
    return null;
  }

  /// React가 하이드레이션 후 렌더링한 ld+json은 DOM에는 script 요소로 존재하지만
  /// type 속성이 넘어오지 않는다. `{"@context":` 로 시작하는 JSON 블롭을 직접 찾는다.
  static Map<String, dynamic>? _ldJsonBareBlob(String src) {
    var searchFrom = 0;
    while (true) {
      final at = src.indexOf('{"@context":', searchFrom);
      if (at < 0) return null;
      searchFrom = at + 1;
      final close = _PageParser._matchBracket(src, at, escapedQuotes: false);
      if (close < 0) continue;
      try {
        final decoded = jsonDecode(src.substring(at, close + 1));
        if (decoded is Map<String, dynamic> && _looksLikePlotSchema(decoded)) {
          return decoded;
        }
      } catch (_) {
        continue;
      }
    }
  }

  /// 플롯 스키마(CreativeWork)만 받는다. 모든 제타 페이지에는 사이트 자체를 가리키는
  /// `{@type: Organization, name: "제타"}` 스키마가 함께 있는데, 이걸 플롯으로
  /// 가져오면 이름만 "제타"인 빈 플롯이 만들어진다.
  static bool _looksLikePlotSchema(Map<String, dynamic> decoded) {
    if (decoded['name'] is! String) return false;
    return decoded['character'] is List ||
        (decoded['author'] is Map && decoded['keywords'] is List);
  }

  /// `\"intros\":[ ... ]`(한 번 이스케이프된 JSON)을 찾아 문자열로 되돌린 뒤 파싱해
  /// 버전별 대사 목록으로 돌려준다. 내레이터(`_NARRATOR_`)와 캐릭터 발화를 구분한다.
  static List<List<SiteIntroMessage>> _extractIntros(String src) {
    const marker = r'\"intros\":[';
    var searchFrom = 0;
    while (true) {
      final keyAt = src.indexOf(marker, searchFrom);
      if (keyAt < 0) return const [];
      final open = keyAt + marker.length - 1;
      final close = _PageParser._matchBracket(src, open, escapedQuotes: true);
      searchFrom = keyAt + 1;
      if (close < 0) continue;
      final raw = src.substring(open, close + 1);
      try {
        // 원문은 "큰 문자열 안에 담긴 JSON"이다. 개행이 문자 그대로 들어 있으면 JSON
        // 문자열 리터럴이 깨지므로 이스케이프하고, 감싸서 한 번 디코딩하면 일반 JSON
        // 텍스트가 된다.
        final safe = raw
            .replaceAll('\r\n', r'\n')
            .replaceAll('\n', r'\n')
            .replaceAll('\r', r'\r')
            .replaceAll('\t', r'\t');
        final unescaped = jsonDecode('"$safe"');
        if (unescaped is! String) continue;
        final decoded = jsonDecode(unescaped);
        if (decoded is! List) continue;
        final versions = <List<SiteIntroMessage>>[];
        for (final intro in decoded) {
          if (intro is! Map) continue;
          final conversation = intro['conversation'];
          final messageList = conversation is Map ? conversation['messages'] : null;
          if (messageList is! List) continue;
          final messages = <SiteIntroMessage>[];
          for (final m in messageList) {
            if (m is! Map) continue;
            final content = m['content'];
            if (content is! String || content.trim().isEmpty) continue;
            final senderId = (m['senderId']?.toString() ?? '').trim();
            final isNarrator = senderId == '_NARRATOR_';
            messages.add(SiteIntroMessage(
              isNarrator: isNarrator,
              senderName: isNarrator ? '' : senderId,
              content: content.trim(),
            ));
          }
          if (messages.isNotEmpty) versions.add(messages);
        }
        if (versions.isNotEmpty) return versions;
      } catch (_) {
        continue;
      }
    }
  }
}
