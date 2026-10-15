import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

/// 디스플레이 수식: `\begin{수식 환경}...\end{...}`(구분자 없이 출력되는 흔한 케이스),
/// `$$...$$`, `\[...\]`. 환경 블록은 문단을 나눠 가운데로 렌더링한다.
final _displayMathPattern = RegExp(
  r'\\begin\{(align\*?|aligned|alignat\*?|equation\*?|gather\*?|multline\*?|eqnarray\*?'
  r'|cases|dcases|rcases|drcases|array|darray|[pbvVB]matrix|smallmatrix|subarray)\}'
  r'([\s\S]*?)'
  r'\\end\{\1\}'
  r'|\$\$([^$]+?)\$\$'
  r'|\\\[((?:[^\\\]]|\\.)+?)\\\]',
  multiLine: true,
);

/// 모델이 `\begin{align}`처럼 구분자 없이 수식 환경을 출력할 때, 렌더러
/// (flutter_math_fork)가 지원하지 않는 환경명을 지원되는 것으로 바꾸는 표.
/// (align/equation/gather 등은 aligned 하나로 동일하게 그려진다.)
final _unsupportedEnvNames = RegExp(
  r'\\(begin|end)\{(align\*?|alignat\*?|equation\*?|gather\*?|multline\*?|eqnarray\*?|dcases|drcases|darray)\}',
);

/// 인라인 수식(`$...$`, `\(...\)`)과 `*지문/행동*` 이탤릭을 한 번에 찾는 패턴.
final _inlineMathOrActionPattern = RegExp(
  // 인라인 `$...$`: 수식 내용이 공백으로 시작/끝나지 않고, 닫는 `$` 뒤에 숫자가
  // 오면 안 된다(Pandoc 규칙). 그렇지 않으면 "그건 $5이고 이건 $10야"처럼 두
  // 화폐 표기 사이가 수식으로 오판된다.
  r'\$([^\s$](?:[^$\n]*[^\s$])?)\$(?![0-9])'
  r'|\\\(((?:[^\\\)]|\\.)+?)\\\)'
  r'|\*([^*]+)\*',
  multiLine: true,
);

/// AI 응답 메시지 본문을 렌더링하는 공용 위젯.
///
/// - `*지문/행동*` 구간은 이탤릭(투명도 [italicAlpha])으로 강조한다.
/// - LaTeX 수식은 flutter_math_fork(KaTeX)로 렌더링한다.
///   인라인 `$...$`, `\(...\)`는 텍스트 흐름 안에서, 디스플레이 `$$...$$`,
///   `\[...\]`는 별도 문단으로 가운데 정렬해 그린다.
/// - 수식이 문장 너비보다 길면 [FittedBox]로 줄여서 넘치지 않게 한다.
/// - 파싱에 실패한 수식은 원문 그대로 보여준다.
///
/// 수식이 하나도 없는 평범한 메시지는 기존과 동일한 [Text.rich] 한 줄로 렌더링되고,
/// 디스플레이 수식이 있을 때만 [Column]으로 문단을 나눈다.
class FormattedMessageText extends StatelessWidget {
  const FormattedMessageText(
    this.content, {
    super.key,
    required this.style,
    this.italicAlpha = 0.7,
  });

  final String content;

  /// 본문 기본 스타일. fontSize는 반드시 설정돼 있어야 한다(수식 렌더러가 이를
  /// 크기 계산에 그대로 쓴다).
  final TextStyle style;

  /// 이탤릭 지문의 색 투명도. 채팅 화면은 0.7, 비주얼 노벨은 0.75를 써 왔다.
  final double italicAlpha;

  @override
  Widget build(BuildContext context) {
    final blocks = _splitDisplayBlocks(content);
    if (blocks.length == 1 && blocks.first.text != null) {
      return Text.rich(
        _buildTextSpans(blocks.first.text!, style),
        style: style,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < blocks.length; i++)
          if (blocks[i].text != null)
            Text.rich(
              // 수식 블록과 맞닿은 경계의 개행은 블록 분리가 이미 해주므로 제거해
              // 빈 줄이 겹치지 않게 한다. 청크 안쪽 개행(문단 구분)은 그대로 둔다.
              _buildTextSpans(
                _trimmedAtMathBoundary(blocks, i),
                style,
              ),
              style: style,
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _buildMath(
                    blocks[i].tex!,
                    display: true,
                    rawSource: blocks[i].rawSource!,
                  ),
                ),
              ),
            ),
      ],
    );
  }

  /// [blocks][i]가 텍스트 청크일 때, 이웃한 블록이 수식이면 그쪽 경계의 공백을
  /// 없앤 본문을 돌려준다.
  String _trimmedAtMathBoundary(List<_MessageBlock> blocks, int i) {
    var text = blocks[i].text!;
    if (i + 1 < blocks.length && blocks[i + 1].tex != null) {
      text = text.trimRight();
    }
    if (i > 0 && blocks[i - 1].tex != null) {
      text = text.trimLeft();
    }
    return text;
  }

  /// 본문을 일반 텍스트 구간과 디스플레이 수식 구간으로 나눈다.
  List<_MessageBlock> _splitDisplayBlocks(String content) {
    final blocks = <_MessageBlock>[];
    var last = 0;
    for (final match in _displayMathPattern.allMatches(content)) {
      if (match.start > last) {
        blocks.add(_MessageBlock.text(content.substring(last, match.start)));
      }
      final envName = match.group(1);
      final String tex;
      if (envName != null) {
        // `\begin{align}...\end{align}` — 구분자 없이 환경만 온 형태.
        // 본문 끝의 군더더기 `\\`(개행 명령)는 정리한다.
        final body =
            match.group(2)!.replaceFirst(RegExp(r'\\\s*$'), '').trim();
        tex = '\\begin{$envName}$body\\end{$envName}';
      } else {
        tex = (match.group(3) ?? match.group(4))!.trim();
      }
      blocks.add(_MessageBlock.math(tex, match.group(0)!));
      last = match.end;
    }
    if (last < content.length) {
      blocks.add(_MessageBlock.text(content.substring(last)));
    }
    return blocks;
  }

  /// 일반 텍스트 구간을 이탤릭 지문과 인라인 수식으로 나눠 span을 만든다.
  InlineSpan _buildTextSpans(String text, TextStyle baseStyle) {
    final spans = <InlineSpan>[];
    var last = 0;
    for (final match in _inlineMathOrActionPattern.allMatches(text)) {
      if (match.start > last) {
        spans.add(TextSpan(text: text.substring(last, match.start)));
      }
      final inlineTex = match.group(1) ?? match.group(2);
      if (inlineTex != null) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _buildMath(inlineTex.trim(), display: false, rawSource: match.group(0)!),
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: match.group(3),
            style: baseStyle.copyWith(
              fontStyle: FontStyle.italic,
              color: baseStyle.color?.withValues(alpha: italicAlpha),
            ),
          ),
        );
      }
      last = match.end;
    }
    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last)));
    }
    return TextSpan(children: spans);
  }

  Widget _buildMath(String tex, {required bool display, required String rawSource}) {
    return Math.tex(
      // 렌더러가 지원하지 않는 환경명(align → aligned 등)은 지원되는 것으로 바꿔준다.
      tex.replaceAllMapped(
        _unsupportedEnvNames,
        (m) {
          final env = m.group(2)!;
          final mapped = switch (env) {
            'align' || 'align*' || 'alignat' || 'alignat*' => 'aligned',
            'equation' || 'equation*' => 'aligned',
            'gather' || 'gather*' => 'aligned',
            'multline' || 'multline*' => 'aligned',
            'eqnarray' || 'eqnarray*' => 'aligned',
            'dcases' => 'cases',
            'drcases' => 'rcases',
            'darray' => 'array',
            _ => env,
          };
          return '\\${m.group(1)}{$mapped}';
        },
      ),
      mathStyle: display ? MathStyle.display : MathStyle.text,
      textStyle: style,
      settings: const TexParserSettings(strict: Strict.ignore),
      onErrorFallback: (_) => Text(rawSource, style: style),
    );
  }
}

/// 나뉜 본문 조각. 일반 텍스트거나 디스플레이 수식이다.
class _MessageBlock {
  _MessageBlock.text(this.text)
      : tex = null,
        rawSource = null;

  _MessageBlock.math(this.tex, this.rawSource) : text = null;

  final String? text;
  final String? tex;

  /// 파싱 실패 시 원문 복원용 구분자를 포함한 원본 문자열.
  final String? rawSource;
}
