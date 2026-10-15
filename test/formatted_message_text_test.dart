import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:microzed/widgets/formatted_message_text.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('수식이 없는 본문은 별도 수식 위젯 없이 렌더링한다', (tester) async {
    await tester.pumpWidget(
      _wrap(const FormattedMessageText('평범한 인사입니다', style: TextStyle(fontSize: 15))),
    );
    expect(find.text('평범한 인사입니다'), findsOneWidget);
    expect(find.byType(Math), findsNothing);
  });

  testWidgets('인라인 \$...\$ 수식을 텍스트 흐름 안에서 렌더링한다', (tester) async {
    await tester.pumpWidget(
      _wrap(const FormattedMessageText('질량은 \$E = mc^2\$로 표현된다', style: TextStyle(fontSize: 15))),
    );
    expect(find.byType(Math), findsOneWidget);
    expect(find.textContaining('질량은', findRichText: true), findsOneWidget);
    expect(find.textContaining('로 표현된다', findRichText: true), findsOneWidget);
  });

  testWidgets('디스플레이 \$\$...\$\$ 수식은 별도 블록으로 렌더링한다', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const FormattedMessageText(
          '답은 다음과 같다\n\$\$\\int_0^1 x\\,dx = \\frac{1}{2}\$\$\n증명 끝.',
          style: TextStyle(fontSize: 15),
        ),
      ),
    );
    expect(find.byType(Math), findsOneWidget);
    expect(find.textContaining('답은 다음과 같다'), findsOneWidget);
    expect(find.textContaining('증명 끝.'), findsOneWidget);
  });

  testWidgets('\\( \\)와 \\[ \\] 구분자도 지원한다', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const FormattedMessageText(r'값이 \(a + b\)이고 \[c + d\]이면 된다', style: TextStyle(fontSize: 15)),
      ),
    );
    expect(find.byType(Math), findsNWidgets(2));
  });

  testWidgets('화폐 표기 \$5, \$10는 수식으로 오판하지 않는다', (tester) async {
    await tester.pumpWidget(
      _wrap(const FormattedMessageText('그건 \$5이고 이건 \$10야', style: TextStyle(fontSize: 15))),
    );
    expect(find.byType(Math), findsNothing);
    expect(find.textContaining('5이고'), findsOneWidget);
  });

  testWidgets('*지문* 이탤릭 규칙은 수식과 함께 동작한다', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const FormattedMessageText(
          '*웃으며* 답은 \$x = 1\$이다',
          style: TextStyle(fontSize: 15, color: Colors.black),
        ),
      ),
    );
    expect(find.byType(Math), findsOneWidget);
    // 이탤릭 지문은 별표를 벗겨낸 내용으로 렌더링된다.
    expect(find.textContaining('웃으며', findRichText: true), findsOneWidget);
    expect(find.textContaining('*'), findsNothing);
  });

  testWidgets('구분자 없는 begin{align} 블록도 수식으로 렌더링한다', (tester) async {
    // 모델이 $/$$ 구분자 없이 \begin{align}만 출력하는 흔한 케이스.
    const content = '그대로 풀려라: \\begin{align}\n'
        '  E &= mc^2                    \\\\\n'
        '  m &= \\frac{m_0}{\\sqrt{1-\\frac{v^2}{c^2}}}\n'
        '\\end{align}';
    await tester.pumpWidget(
      _wrap(const FormattedMessageText(content, style: TextStyle(fontSize: 15))),
    );
    await tester.pump();
    expect(find.byType(Math), findsOneWidget);
    // 렌더에 성공했으므로 원문 LaTeX이 텍스트로 남아 있으면 안 된다.
    expect(find.textContaining('\\begin{align}'), findsNothing);
    expect(find.textContaining('frac'), findsNothing);
  });

  testWidgets('지원하지 않는 환경명(gather)도 치환해 렌더링한다', (tester) async {
    const content = r'\begin{gather} x = 1 \end{gather}';
    await tester.pumpWidget(
      _wrap(const FormattedMessageText(content, style: TextStyle(fontSize: 15))),
    );
    await tester.pump();
    expect(find.byType(Math), findsOneWidget);
    expect(find.textContaining(r'\begin{gather}'), findsNothing);
  });

  testWidgets('잘못된 수식은 원문 그대로 되돌려 보여준다', (tester) async {
    await tester.pumpWidget(
      _wrap(const FormattedMessageText(r'수식 $\frac{$ 이상함', style: TextStyle(fontSize: 15))),
    );
    // 파싱 실패 시 Math 위젯의 onErrorFallback가 원문을 보여준다.
    expect(find.textContaining('이상함'), findsWidgets);
  });
}
