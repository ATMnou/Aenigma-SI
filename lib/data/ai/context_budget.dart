import 'dart:math';

import '../db/database.dart';

/// 모델별 토크나이저 없이 쓰는 토큰 수 추정. 한도를 넘기지 않는 것이 목적이라 조금 많게 잡는다.
int estimateTokens(String text) {
  var ascii = 0;
  var other = 0;
  for (final unit in text.codeUnits) {
    unit < 128 ? ascii++ : other++;
  }
  // 영문은 대략 4글자에 1토큰, 한글/한자/가나는 한 글자에 1토큰 안팎이다.
  return (ascii / 3.5).ceil() + other;
}

/// 역할 태그 등 메시지 하나마다 붙는 부가 토큰.
const _messageOverhead = 4;

/// Max Tokens를 비워둔 프리셋에서 답변 몫으로 남겨둘 토큰.
const _defaultReplyTokens = 1024;

extension AiPresetRequestOptions on AiPreset {
  /// [stopSequences] 원문을 요청에 실을 목록으로 바꾼다. OpenAI가 4개까지만 받는다.
  List<String> get stopStrings => stopSequences
      .split(RegExp(r'\r?\n'))
      .where((line) => line.isNotEmpty)
      .map((line) => line.replaceAll(r'\n', '\n'))
      .take(4)
      .toList();

  /// [contents](시간순) 중 앞에서부터 몇 개를 빼야 컨텍스트 제한 안에 들어오는지.
  ///
  /// 토큰 제한([contextTokens])에서 답변 몫과 [reservedTokens](시스템 프롬프트 등 항상
  /// 보내는 내용)를 뺀 만큼만 최신 메시지부터 채운다. 마지막 메시지는 아무리 길어도 남긴다.
  /// [useMessageLimit]이 true면 개수 제한([contextLength])도 함께 적용한다.
  int droppedMessageCount(List<String> contents, {int reservedTokens = 0, bool useMessageLimit = true}) {
    var start = 0;
    final messageLimit = contextLength;
    if (useMessageLimit && messageLimit != null && messageLimit > 0) {
      start = max(0, contents.length - messageLimit);
    }
    final tokenLimit = contextTokens;
    if (tokenLimit == null || tokenLimit <= 0 || contents.isEmpty) return start;

    var remaining = tokenLimit - (maxTokens ?? _defaultReplyTokens) - reservedTokens;
    var firstKept = contents.length;
    for (var i = contents.length - 1; i >= start; i--) {
      remaining -= estimateTokens(contents[i]) + _messageOverhead;
      if (remaining < 0 && firstKept < contents.length) break;
      firstKept = i;
      if (remaining < 0) break;
    }
    return firstKept;
  }
}
