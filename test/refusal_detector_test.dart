import 'package:flutter_test/flutter_test.dart';
import 'package:microzed/data/ai/refusal_detector.dart';

void main() {
  test('detects Korean refusals', () {
    expect(isRefusalText('죄송합니다. 그 요청은 도와드릴 수 없어요.'), true);
    expect(isRefusalText('정책상 해당 내용을 제공해 드릴 수 없어요.'), true);
  });

  test('detects English refusals', () {
    expect(isRefusalText("I'm sorry, but I can't help with that."), true);
    expect(isRefusalText('I must refuse this request as it violates my guidelines.'), true);
  });

  test('does not flag normal replies', () {
    expect(isRefusalText('안녕하세요! 오늘은 검은 머리칼을 흩날리며 그가 나타났다.'), false);
    expect(isRefusalText('미안, 늦었지? 어서 들어와.'), false);
  });

  test('does not flag long texts containing apology words', () {
    final long = '죄송하다는 말을 들었다. ' * 60;
    expect(long.length > 800, true);
    expect(isRefusalText(long), false);
  });

  test('empty text is not a refusal', () {
    expect(isRefusalText('   '), false);
  });
}
