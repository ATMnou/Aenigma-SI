import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

/// 기본(범용 AI 대화) AI 답변 렌더러. 마크다운 문법(제목/굵게/기울임/목록/
/// 인용/표/링크)과 코드 상자(``` 펜스 블록·인라인 코드)를 적극 지원한다.
///
/// 말풍선 배경 위에 얹는 용도라 배경은 투명하고, 본문 색상은 [textStyle]을
/// 그대로 따른다. 코드 블록은 말풍선과 구분되도록 어두운 상자로 그린다.
class BasicMarkdownText extends StatelessWidget {
  const BasicMarkdownText(this.data, {super.key, required this.textStyle});

  final String data;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    final sheet = MarkdownStyleSheet(
      p: textStyle,
      h1: textStyle.copyWith(fontSize: (textStyle.fontSize ?? 14) + 6, fontWeight: FontWeight.bold),
      h2: textStyle.copyWith(fontSize: (textStyle.fontSize ?? 14) + 4, fontWeight: FontWeight.bold),
      h3: textStyle.copyWith(fontSize: (textStyle.fontSize ?? 14) + 2, fontWeight: FontWeight.bold),
      h4: textStyle.copyWith(fontWeight: FontWeight.bold),
      h5: textStyle.copyWith(fontWeight: FontWeight.bold),
      h6: textStyle.copyWith(fontWeight: FontWeight.bold),
      em: textStyle.copyWith(fontStyle: FontStyle.italic),
      strong: textStyle.copyWith(fontWeight: FontWeight.bold),
      del: textStyle.copyWith(decoration: TextDecoration.lineThrough),
      a: textStyle.copyWith(decoration: TextDecoration.underline),
      blockquote: textStyle.copyWith(fontStyle: FontStyle.italic),
      blockquoteDecoration: BoxDecoration(
        border: Border(left: BorderSide(color: textStyle.color?.withValues(alpha: 0.4) ?? Colors.grey, width: 3)),
      ),
      code: TextStyle(
        fontFamily: 'monospace',
        fontFamilyFallback: const ['Courier'],
        fontSize: (textStyle.fontSize ?? 14) - 1,
        // 코드 상자(다크 배경)와 인라인 코드(다크 pill) 모두에서 읽히도록 밝은 색.
        color: const Color(0xFFE8E8E8),
        backgroundColor: Colors.black.withValues(alpha: 0.35),
      ),
      codeblockDecoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(8),
      ),
      codeblockPadding: const EdgeInsets.all(12),
    );
    return MarkdownBody(
      data: data,
      selectable: true,
      styleSheet: sheet,
      onTapLink: (_, _, _) {},
    );
  }
}
