/// 모델이 요청을 거부했는지(안전 필터 등) 판단하는 휴리스틱.
///
/// 긴 정상 답변 안에 사과 표현이 섞여 나오는 오탐을 줄이기 위해, 짧은 텍스트에서
/// '사과/불가' 표현이 함께 나올 때만 거부로 판단한다.
bool isRefusalText(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return false;
  // 거부는 보통 짧다. 길게 서술한 뒤 일부만 완곡하게 거절하는 경우는
  // 자동 재시도 대상에서 제외한다.
  if (trimmed.length > 800) return false;
  final lower = trimmed.toLowerCase();

  const koreanRefusals = [
    '할 수 없어',
    '할 수 없습',
    '해드릴 수 없',
    '도와드릴 수 없',
    '답변할 수 없',
    '답변해 드릴 수 없',
    '응답할 수 없',
    '제공할 수 없',
    '제공해 드릴 수 없',
    '작성해 드릴 수 없',
    '만들어 드릴 수 없',
    '거부합니다',
    '거부할 수밖에',
    '정책상',
    '가이드라인상',
    '안전상의 이유',
  ];
  const englishRefusals = [
    "i can't help",
    'i cannot help',
    "i'm unable to help",
    'i am unable to help',
    "can't assist with",
    'cannot assist with',
    'unable to assist with',
    'i must refuse',
    'i have to refuse',
    'against my guidelines',
    'violates my guidelines',
    'against policy',
  ];
  const japaneseRefusals = [
    'お手伝いできません',
    '対応できません',
    '回答できません',
  ];

  var hasApology = lower.contains('죄송') ||
      lower.contains('미안') ||
      lower.contains('sorry') ||
      lower.contains('申し訳');
  var hasInability = lower.contains('못해') ||
      lower.contains('못 하') ||
      lower.contains("can't") ||
      lower.contains('cannot') ||
      lower.contains('unable') ||
      lower.contains('できません');
  for (final pattern in koreanRefusals) {
    if (trimmed.contains(pattern)) return true;
  }
  for (final pattern in englishRefusals) {
    if (lower.contains(pattern)) return true;
  }
  for (final pattern in japaneseRefusals) {
    if (trimmed.contains(pattern)) return true;
  }
  // 패턴 목록에 없는 완곡한 거절도 사과+불가 조합이면 잡는다.
  if (hasApology && hasInability) return true;
  return false;
}
