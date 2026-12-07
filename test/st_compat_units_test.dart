import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:microzed/data/ai/context_budget.dart';
import 'package:microzed/data/ai/prompt_builder.dart';
import 'package:microzed/data/ai/prompt_macros.dart';
import 'package:microzed/data/chat_transfer/chat_transfer_service.dart';
import 'package:microzed/data/db/database.dart';
import 'package:microzed/data/lore/lore_entry_options.dart';
import 'package:microzed/data/lore/lore_matcher.dart';

LorebookEntry _entry({
  String keywords = '',
  LoreEntryOptions options = const LoreEntryOptions(),
}) =>
    LorebookEntry(
      id: 1,
      lorebookId: 1,
      title: '',
      keywords: keywords,
      content: '본문',
      sortOrder: 0,
      enabled: options.enabled,
      isConstant: options.isConstant,
      secondaryKeywords: options.secondaryKeywords,
      selectiveLogic: options.selectiveLogic,
      caseSensitive: options.caseSensitive,
      matchWholeWords: options.matchWholeWords,
      scanDepth: options.scanDepth,
      insertionOrder: options.insertionOrder,
    );

AiPreset _preset({int? contextLength, int? contextTokens, int? maxTokens, String stop = ''}) => AiPreset(
      id: 1,
      name: 'p',
      description: '',
      baseUrl: '',
      modelName: '',
      temperature: 1,
      isDefault: false,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      maxTokens: maxTokens,
      contextLength: contextLength,
      additionalSystemPrompt: '',
      isLocal: false,
      openRouterZdrOnly: false,
      openRouterExcludeChinaProviders: false,
      openRouterExcludeTrainingProviders: false,
      endpointFormat: AiEndpointFormat.openAiCompatible,
      supportsVision: false,
      hideReasoning: false,
      reasoningPrefillEnabled: false,
      reasoningPrefillText: '',
      autoRetryOnRefusal: false,
      refusalMaxRetries: 2,
      stopSequences: stop,
      contextTokens: contextTokens,
    );

void main() {
  group('로어북 매칭', () {
    test('정규식 키 안의 콤마는 나누지 않는다', () {
      expect(LoreKeywords.split(r'마을, /a{1,3}b/i ,광장'), ['마을', r'/a{1,3}b/i', '광장']);
      expect(LoreKeywords.split('/home, and/or'), ['/home', 'and/or']);
      expect(LoreKeywords.split(' , '), isEmpty);
    });

    test('항상 활성은 키워드 없이 켜지고, 꺼진 항목은 항상 활성이어도 켜지지 않는다', () {
      expect(LoreMatcher.isActive(_entry(options: const LoreEntryOptions(isConstant: true)), []), true);
      expect(
        LoreMatcher.isActive(_entry(options: const LoreEntryOptions(isConstant: true, enabled: false)), []),
        false,
      );
      expect(LoreMatcher.isActive(_entry(), ['아무 말']), false);
    });

    test('보조 키워드 조건 4종', () {
      bool active(LoreSelectiveLogic logic, String text) => LoreMatcher.isActive(
            _entry(
              keywords: '용',
              options: LoreEntryOptions(secondaryKeywords: '불,얼음', selectiveLogic: logic),
            ),
            [text],
          );
      expect(active(LoreSelectiveLogic.andAny, '용과 불'), true);
      expect(active(LoreSelectiveLogic.andAny, '용'), false);
      expect(active(LoreSelectiveLogic.andAll, '용과 불'), false);
      expect(active(LoreSelectiveLogic.andAll, '용과 불과 얼음'), true);
      expect(active(LoreSelectiveLogic.notAny, '용'), true);
      expect(active(LoreSelectiveLogic.notAny, '용과 불'), false);
      expect(active(LoreSelectiveLogic.notAll, '용과 불'), true);
      expect(active(LoreSelectiveLogic.notAll, '용과 불과 얼음'), false);
      // 주 키워드가 없으면 보조 키워드만으로는 켜지지 않는다.
      expect(active(LoreSelectiveLogic.notAny, '고양이'), false);
    });

    test('스캔 깊이는 항목 설정이 로어북 설정보다 우선한다', () {
      const messages = ['마을에 갔다', '밥을 먹었다', '잠을 잤다'];
      expect(LoreMatcher.isActive(_entry(keywords: '마을'), messages), true);
      expect(LoreMatcher.isActive(_entry(keywords: '마을'), messages, bookScanDepth: 2), false);
      expect(
        LoreMatcher.isActive(
          _entry(keywords: '마을', options: const LoreEntryOptions(scanDepth: 3)),
          messages,
          bookScanDepth: 2,
        ),
        true,
      );
    });

    test('단어 단위/대소문자/정규식', () {
      expect(LoreMatcher.matchKey('the category', 'cat'), true);
      expect(LoreMatcher.matchKey('the category', 'cat', wholeWords: true), false);
      expect(LoreMatcher.matchKey('마법을 쓴다', '마법', wholeWords: true), true);
      expect(LoreMatcher.matchKey('Cat', 'cat', caseSensitive: true), false);
      expect(LoreMatcher.matchKey('드래곤 12마리', r'/드래곤 \d+마리/'), true);
      expect(LoreMatcher.matchKey('DRAGON', '/dragon/'), false);
      expect(LoreMatcher.matchKey('DRAGON', '/dragon/i'), true);
      // 문법이 틀린 정규식은 예외 없이 일반 문자열로 취급한다.
      expect(LoreMatcher.matchKey('abc', '/(abc/'), false);
    });

    test('World Info와 character_book의 서로 다른 필드 이름을 같은 값으로 읽는다', () {
      final worldInfo = LoreEntryOptions.fromExternalJson({
        'keysecondary': ['불'],
        'selective': true,
        'selectiveLogic': 3,
        'constant': true,
        'order': 50,
        'scanDepth': 5,
        'caseSensitive': true,
        'matchWholeWords': null,
      });
      final cardBook = LoreEntryOptions.fromExternalJson({
        'secondary_keys': ['불'],
        'selective': true,
        'constant': true,
        'insertion_order': 50,
        'extensions': {'selectiveLogic': 3, 'scan_depth': 5, 'case_sensitive': true},
      });
      for (final options in [worldInfo, cardBook]) {
        expect(options.secondaryKeywords, '불');
        expect(options.selectiveLogic, LoreSelectiveLogic.andAll);
        expect(options.isConstant, true);
        expect(options.insertionOrder, 50);
        expect(options.scanDepth, 5);
        expect(options.caseSensitive, true);
        expect(options.matchWholeWords, false);
      }
    });
  });

  group('매크로', () {
    test('random/pick/roll', () {
      expect(['a', 'b'], contains(PromptMacros.resolve('{{random::a::b}}')));
      expect(['a', 'b,c'], contains(PromptMacros.resolve(r'{{random:a,b\,c}}')));
      expect(
        {for (var i = 0; i < 20; i++) PromptMacros.resolve('{{pick::a::b::c::d}}', pickSeed: 7)},
        hasLength(1),
      );
      for (var i = 0; i < 50; i++) {
        final roll = int.parse(PromptMacros.resolve('{{roll:2d6+3}}', random: Random(i)));
        expect(roll, inInclusiveRange(5, 15));
      }
      expect(int.parse(PromptMacros.resolve('{{roll 20}}')), inInclusiveRange(1, 20));
      expect(PromptMacros.resolve('{{roll:abc}}'), '{{roll:abc}}');
    });

    test('날짜/공백/주석', () {
      final now = DateTime(2026, 12, 7, 9, 5);
      expect(
        PromptMacros.resolve('{{date}} {{weekday}} {{time}} {{isodate}}', now: now),
        '2026년 12월 7일 월요일 09:05 2026-12-07',
      );
      expect(PromptMacros.resolve('a{{newline}}b{{// 메모}}{{noop}}c'), 'a\nbc');
      expect(PromptMacros.resolve('a\n\n{{trim}}\n\nb'), 'ab');
    });

    test('이름 자리표시자와 중첩, 모르는 매크로', () {
      expect(PromptMacros.resolve('<USER>와 {{Char}}', charName: '루나'), '{{user}}와 루나');
      expect(PromptMacros.resolve('{{random::{{user}}::{{user}}}}'), '{{user}}');
      expect(PromptMacros.resolve('{{getvar::hp}} {{char}}'), '{{getvar::hp}} {{char}}');
    });
  });

  group('이어쓰기 합치기', () {
    test('끊긴 자리에 맞춰 붙인다', () {
      expect(PromptBuilder.joinContinuation('@루나: 안녕하', '세요.'), '@루나: 안녕하세요.');
      expect(PromptBuilder.joinContinuation('@루나: 안녕.', '잘 지냈어?'), '@루나: 안녕. 잘 지냈어?');
      expect(PromptBuilder.joinContinuation('@루나: 안녕.', '  '), '@루나: 안녕.');
    });

    test('같은 화자 태그와 반복된 원문은 걷어내고, 화자가 바뀌면 나눈다', () {
      expect(PromptBuilder.joinContinuation('@루나: 안녕하', '@루나: 세요.'), '@루나: 안녕하세요.');
      expect(PromptBuilder.joinContinuation('@루나: 안녕하', '@루나: 안녕하세요.'), '@루나: 안녕하세요.');
      expect(PromptBuilder.joinContinuation('@루나: 안녕.', '@민준: 어.'), '@루나: 안녕.\n\n@민준: 어.');
    });
  });

  test('깊이 삽입은 뒤에서부터 세고, 기록이 짧으면 맨 앞에 넣는다', () {
    final messages = [
      for (final c in ['1', '2', '3']) {'role': 'user', 'content': c},
    ];
    List<String?> inject(int depth) => PromptBuilder.injectAtDepth(
          messages,
          [DepthInjection(content: 'N', depth: depth)],
        ).map((m) => m['content']).toList();
    expect(inject(0), ['1', '2', '3', 'N']);
    expect(inject(1), ['1', '2', 'N', '3']);
    expect(inject(10), ['N', '1', '2', '3']);
  });

  test('중간 system 메시지는 이웃한 user 메시지로 접는다', () {
    final folded = PromptBuilder.foldSystemMessages([
      {'role': 'system', 'content': 'S1'},
      {'role': 'system', 'content': 'S2'},
      {'role': 'assistant', 'content': 'A'},
      {'role': 'system', 'content': 'N'},
      {'role': 'user', 'content': 'U'},
      {'role': 'system', 'content': 'P'},
    ]);
    expect(folded, [
      {'role': 'system', 'content': 'S1\n\nS2'},
      {'role': 'assistant', 'content': 'A'},
      {'role': 'user', 'content': 'N\n\nU\n\nP'},
    ]);
  });

  test('컨텍스트 제한: 개수와 토큰 중 더 많이 자르는 쪽을 따르고 마지막 메시지는 남긴다', () {
    final contents = List.filled(10, '가' * 96); // 메시지당 96 + 부가 4 = 100토큰
    expect(_preset().droppedMessageCount(contents), 0);
    expect(_preset(contextLength: 4).droppedMessageCount(contents), 6);
    expect(_preset(contextTokens: 600, maxTokens: 100).droppedMessageCount(contents), 5);
    expect(_preset(contextTokens: 600, maxTokens: 100).droppedMessageCount(contents, reservedTokens: 200), 7);
    expect(_preset(contextTokens: 600, maxTokens: 100, contextLength: 2).droppedMessageCount(contents), 8);
    expect(_preset(contextTokens: 10, maxTokens: 100).droppedMessageCount(contents), 9);
    expect(_preset(contextTokens: 10).droppedMessageCount([]), 0);
  });

  test('중단 문자열은 줄 단위로 나누고 4개까지만 쓴다', () {
    expect(_preset(stop: '유저:\n\\n\\n\n\nc\nd\ne').stopStrings, ['유저:', '\n\n', 'c', 'd']);
  });

  test('SillyTavern send_date 형식들을 읽는다', () {
    expect(ChatTransferService.parseSendDate('2024-07-12@01h31m37s123ms'), DateTime.utc(2024, 7, 12, 1, 31, 37).toLocal());
    expect(ChatTransferService.parseSendDate('2024-6-5 @14h 56m 50s 682ms'), DateTime.utc(2024, 6, 5, 14, 56, 50).toLocal());
    expect(ChatTransferService.parseSendDate('June 19, 2023 2:20pm'), DateTime(2023, 6, 19, 14, 20));
    expect(ChatTransferService.parseSendDate('2026-01-02T03:04:05.000Z'), DateTime.utc(2026, 1, 2, 3, 4, 5).toLocal());
    expect(ChatTransferService.parseSendDate(1700000000000), DateTime.fromMillisecondsSinceEpoch(1700000000000));
    expect(ChatTransferService.parseSendDate('언젠가'), isNull);
  });
}
