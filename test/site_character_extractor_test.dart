import 'package:flutter_test/flutter_test.dart';

import 'package:microzed/data/explore/site_character_extractor.dart';

void main() {
  group('JanitorAI', () {
    const characterId = '3d5cec1e-d3dd-4f87-8e09-7e54fcdb485e';
    const pageUrl = 'https://janitorai.com/characters/${characterId}_character-multi-char-template';

    test('공개 봇(평문 JSON 임베드)을 카드 초안으로 파싱한다', () {
      final source = '''
<script>var data = {"allow_proxy":true,"avatar":"ZaIumFN1_LP5DDbsHmr5d.webp",
"creator_name":"JRayzzz","custom_tags":["template"],
"description":"<p style=\\"text-align:center\\">Hello <b>world</b></p>",
"example_dialogs":null,"first_message":null,"first_messages":null,
"id":"$characterId","is_public":true,"name":"MULTI-CHAR TEMPLATE",
"personality":"He likes \\"quotes\\" and speaks.","scenario":"A test scenario.",
"showDefinitionOverride":false,"showdefinition":true,"tags":["male","fantasy"]};</script>
''';
      final draft = SiteCharacterExtractor.parse(url: pageUrl, pageSource: source);
      expect(draft, isNotNull);
      expect(draft!.name, 'MULTI-CHAR TEMPLATE');
      expect(draft.description, 'Hello world');
      expect(draft.personality, 'He likes "quotes" and speaks.');
      expect(draft.scenario, 'A test scenario.');
      expect(draft.hiddenDefinition, isFalse);
      expect(draft.needsLogin, isFalse);
      expect(draft.importable, isTrue);
      expect(draft.creatorName, 'JRayzzz');
      expect(draft.tags, containsAll(['male', 'fantasy', 'template']));
      expect(
        draft.avatarUrl,
        'https://ella.janitorai.com/bot-avatars/ZaIumFN1_LP5DDbsHmr5d.webp?width=800',
      );
    });

    test('이스케이프된 JSON 임베드 형태도 파싱한다', () {
      final source = '''
<script>self.__next_f.push([1,"...\\"id\\":\\"$characterId\\",\\"avatar\\":\\"abc.webp\\",
\\"name\\":\\"Mafia Boss\\",\\"description\\":\\"A cold mafia boss.\\",
\\"personality\\":\\"Ruthless but kind.\\",\\"first_message\\":\\"*He lights a cigarette.*\\",
\\"tags\\":[\\"male\\",\\"mafia\\"],\\"showdefinition\\":true..."]);</script>
''';
      final draft = SiteCharacterExtractor.parse(url: pageUrl, pageSource: source);
      expect(draft, isNotNull);
      expect(draft!.name, 'Mafia Boss');
      expect(draft.personality, 'Ruthless but kind.');
      expect(draft.firstMessage, '*He lights a cigarette.*');
      expect(draft.tags, containsAll(['male', 'mafia']));
      expect(draft.avatarUrl, 'https://ella.janitorai.com/bot-avatars/abc.webp?width=800');
      expect(draft.importable, isTrue);
    });

    test('showdefinition이 false인 숨김 봇은 복제 불가로 표시된다', () {
      final source = '''
{"id":"$characterId","name":"Willson Wáng","description":"Nice guy.",
"personality":null,"scenario":null,"first_message":null,"showdefinition":false}
''';
      final draft = SiteCharacterExtractor.parse(url: pageUrl, pageSource: source);
      expect(draft!.hiddenDefinition, isTrue);
      expect(draft.importable, isFalse);
    });

    test('정의가 공개인데 정의 필드가 없으면 로그인 필요로 표시한다', () {
      final source = '''
{"id":"$characterId","name":"Mafia Boss","description":"Short bio.",
"personality":null,"scenario":null,"first_message":null,"showdefinition":true}
''';
      final draft = SiteCharacterExtractor.parse(url: pageUrl, pageSource: source);
      expect(draft!.hiddenDefinition, isFalse);
      expect(draft.needsLogin, isTrue);
      expect(draft.importable, isFalse);
    });

    test('alternate greetings(first_messages)를 인트로 후보로 읽는다', () {
      final source = '''
{"id":"$characterId","name":"Greeting bot","description":"d",
"first_message":"First!","first_messages":["First!","Second one.","Third one."],
"showdefinition":true}
''';
      final draft = SiteCharacterExtractor.parse(url: pageUrl, pageSource: source);
      expect(draft!.firstMessage, 'First!');
      expect(draft.alternateGreetings, ['Second one.', 'Third one.']);
    });

    test('null인 배열 키 뒤의 엉뚱한 배열을 가져오지 않는다(비로그인 JAI 페이지)', () {
      // 비로그인 JAI 페이지의 실제 형태: 정의 필드는 전부 null이고, 태그는 객체 배열로
      // 뒤쪽에 있다. first_messages가 null인데 뒤의 tags 배열을 인트로로 가져오면
      // 태그 이름('👨 Male')이 첫 메시지로 잘못 들어갔었다.
      final source = '''
{"id":"$characterId","name":"Mafia Boss","description":"d",
"personality":null,"scenario":null,"first_message":null,
"showdefinition":true,"tags":[{"id":1,"name":"👨 Male","slug":"male"},
{"id":5,"name":"🧑‍🎨 OC","slug":"oc"}],"first_messages":null}
''';
      final draft = SiteCharacterExtractor.parse(url: pageUrl, pageSource: source);
      expect(draft!.firstMessage, isEmpty);
      expect(draft.alternateGreetings, isEmpty);
      expect(draft.tags, ['👨 Male', '🧑‍🎨 OC']);
      // 정의가 없으므로 로그인 안내로 끝나야 한다(빈 데이터를 가져오지 않음).
      expect(draft.needsLogin, isTrue);
      expect(draft.importable, isFalse);
    });

    test('이스케이프 형태의 값은 이중 디코딩으로 실제 개행을 복원한다', () {
      // 제타 SSR의 longDescription은 한 번 이스케이프된 JSON-in-JSON이라 개행이
      // \\n으로 저장된다. 디코딩을 한 번만 하면 글자 그대로 '\n'이 보였었다.
      const source = r'<script>data = {\"longDescription\":\"첫 줄\\n둘째 줄\"};</script>';
      final draft = SiteCharacterExtractor.parse(
        url: 'https://zeta-ai.io/ko/plots/10a176fe-b22a-48e0-ba55-ffa210f3f5a8/profile',
        pageSource: source,
      );
      expect(draft, isNotNull);
      expect(draft!.description, '첫 줄\n둘째 줄');
    });

    test('사이트 자체(Organization) 스키마는 플롯으로 받아들이지 않는다', () {
      // 제타의 모든 페이지에는 {"@type":"Organization","name":"제타"} 스키마가 있다.
      // 이걸 플롯으로 가져오면 이름만 '제타'인 빈 플롯이 만들어졌었다.
      const source = '''
<script type="application/ld+json">{"@context":"https://schema.org",
"@type":"Organization","name":"제타","url":"https://zeta-ai.io/"}</script>
<script>self.__next_f.push([1,"...\\"intros\\":[{\\"conversation\\":{\\"messages\\":[{\\"type\\":\\"text\\",\\"content\\":\\"*등장*\\",\\"senderType\\":\\"BOT\\"}]}}]..."]);</script>
''';
      final draft = SiteCharacterExtractor.parse(
        url: 'https://zeta-ai.io/ko/plots/10a176fe-b22a-48e0-ba55-ffa210f3f5a8/profile',
        pageSource: source,
      );
      // 플롯 스키마가 없으므로 이름은 비어 있다 → 가져올 수 없음.
      expect(draft, isNotNull);
      expect(draft!.name, isEmpty);
      expect(draft.importable, isFalse);
    });
  });

  group('Zeta', () {
    const plotUrl = 'https://zeta-ai.io/ko/plots/10a176fe-b22a-48e0-ba55-ffa210f3f5a8/profile';

    test('JSON-LD와 이스케이프 인트로를 함께 파싱한다', () {
      // 실제 페이지와 같은 구조: ld+json(평문) + 한 번 이스케이프된 인트로/긴 설명.
      const ldJson =
          '<script type="application/ld+json">{"@context":"https://schema.org","@type":"CreativeWork",'
          '"name":"Chaebol Iljin Squad","description":"The top-tier chaebol delinquent squad",'
          '"image":"https://image.zeta-ai.io/cover.jpeg",'
          '"author":{"@type":"Person","name":"-heart","additionalName":"abcp0"},'
          '"keywords":["Delinquents","School"],'
          '"character":[{"@type":"Person","name":"Han Doyun","description":"Stats: 190cm","image":"https://image.zeta-ai.io/doyun.jpeg"},'
          '{"@type":"Person","name":"Kang Minjun","description":"Stats: 185cm","image":"https://image.zeta-ai.io/minjun.jpeg"}]}</script>';
      // Dart 문자열에서 \\\" == 원문 \" (한 번 이스케이프된 JSON), \\\\n == 원문 \n(JSON 개행).
      const escapedPayload = r'''
<script>self.__next_f.push([1,"...isUsingDefaultName\":true}],\"conversations\":null,\"intros\":[{\"conversation\":{\"messages\":[{\"type\":\"text\",\"content\":\"*The squad arrives at school.*\\nThey own the place.\",\"senderType\":\"BOT\",\"senderId\":\"_NARRATOR_\"}],\"cyoaChoices\":null},\"publicConversationMessageCount\":1}],\"isLongDescriptionPublic\":true,\"longDescription\":\"The number one delinquents in the school.\"..."]);</script>
''';
      final draft = SiteCharacterExtractor.parse(
        url: plotUrl,
        pageSource: '$ldJson\n$escapedPayload',
      );
      expect(draft, isNotNull);
      expect(draft!.name, 'Chaebol Iljin Squad');
      // 플롯 설명은 태그라인+긴 설명만. 캐릭터는 별도 목록으로 나온다.
      expect(
        draft.description,
        'The top-tier chaebol delinquent squad\n\n'
        'The number one delinquents in the school.',
      );
      expect(draft.characters, hasLength(2));
      expect(draft.characters[0].name, 'Han Doyun');
      expect(draft.characters[0].description, 'Stats: 190cm');
      expect(draft.characters[0].imageUrl, 'https://image.zeta-ai.io/doyun.jpeg');
      expect(draft.characters[1].name, 'Kang Minjun');
      expect(draft.firstMessage, '*The squad arrives at school.*\nThey own the place.');
      expect(draft.introVersions, hasLength(1));
      expect(draft.introVersions[0], hasLength(1));
      expect(draft.introVersions[0].single.isNarrator, isTrue);
      expect(draft.introVersions[0].single.content, '*The squad arrives at school.*\nThey own the place.');
      expect(draft.creatorName, '@abcp0');
      expect(draft.tags, ['Delinquents', 'School']);
      expect(draft.importable, isTrue);
    });
  });

  group('isSupportedDetailPage', () {
    test('캐릭터/플롯 상세 페이지만 지원한다', () {
      expect(
        SiteCharacterExtractor.isSupportedDetailPage(
          'https://janitorai.com/characters/3d5cec1e-d3dd-4f87-8e09-7e54fcdb485e_character-x',
        ),
        isTrue,
      );
      expect(
        SiteCharacterExtractor.isSupportedDetailPage(
          'https://zeta-ai.io/ko/plots/10a176fe-b22a-48e0-ba55-ffa210f3f5a8/profile',
        ),
        isTrue,
      );
      expect(SiteCharacterExtractor.isSupportedDetailPage('https://janitorai.com/'), isFalse);
      expect(
        SiteCharacterExtractor.isSupportedDetailPage('https://zeta-ai.io/ko/search?keyword=%23로맨스'),
        isFalse,
      );
      expect(
        SiteCharacterExtractor.isSupportedDetailPage('https://example.com/characters/3d5cec1e-d3dd-4f87-8e09-7e54fcdb485e'),
        isFalse,
      );
    });
  });
}
