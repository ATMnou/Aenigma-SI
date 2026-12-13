import 'plot_plugin_settings.dart';
import 'plugin_state.dart';

/// 주사위를 굴리고 결과를 받아들이면 채팅에 보내는 유저 메시지의 첫 글자. AI 지침에서도 이
/// 표시로 주사위 결과 메시지를 알아본다.
const String diceResultMarker = '🎲';

/// 플러그인 설정 + 지금 상태로 AI 시스템 프롬프트 뒤에 붙일 지침 블록을 만든다.
/// AI 지침은 앱의 다른 프롬프트와 마찬가지로 한국어로 쓴다.
class PluginPromptBuilder {
  static const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];

  static String build({
    required PlotPluginSettings settings,
    required PluginState state,
    required bool endingAutoSuggest,
  }) {
    if (!settings.anyEnabled) return '';
    final sections = <String>[];

    if (settings.clockEnabled) sections.add(_clock(state.clock ?? defaultPluginClock));
    if (settings.questEnabled) sections.add(_quests(state));
    if (settings.tierListEnabled && state.tierList != null && state.tierList!.isConfigured) {
      sections.add(_tierList(state.tierList!));
    }
    if (settings.lovelineEnabled) sections.add(_loveline(state.love));
    if (settings.suddenEventEnabled) sections.add(_suddenEvent(settings, state.event));
    final eventActive = state.event != null && state.event!.isActive;
    if (settings.diceEnabled) sections.add(_dice(settings, eventActive: eventActive));
    if (settings.endingEnabled && endingAutoSuggest) sections.add(_ending());

    if (sections.isEmpty) return '';
    return [
      '[플러그인 규칙 - 매우 중요]\n'
          '아래 플러그인 상태는 플레이어 화면에 그대로 표시됩니다. 상태를 바꿔야 할 때는 응답 본문을 다 쓴 뒤 맨 끝에, '
          '대괄호로 감싼 태그를 한 줄에 하나씩 붙이세요. 태그는 플레이어에게 보이지 않으니 본문에서 태그 내용을 '
          '설명하거나 언급하지 마세요. 바뀐 것이 없으면 태그를 쓰지 마세요.',
      ...sections,
    ].join('\n\n');
  }

  static String formatClock(DateTime time) {
    String two(int v) => v.toString().padLeft(2, '0');
    final year = time.year.toString().padLeft(4, '0');
    return '$year-${two(time.month)}-${two(time.day)} ${two(time.hour)}:${two(time.minute)}';
  }

  static String _clock(DateTime time) {
    final weekday = _weekdays[time.weekday - 1];
    return '[달력·시계]\n'
        '현재 이야기 속 시각: ${formatClock(time)} ($weekday요일)\n'
        '- 이번 응답에서 시간이 흘렀다면(잠들었다 깨기, 먼 길 이동, 식사, 장면 전환 등) [TIME YYYY-MM-DD HH:MM] 형식으로 '
        '새 시각을 적으세요. 짧은 대화만 오간 장면이면 몇 분만 진행하거나 생략하세요.\n'
        '- 회상 장면이 아닌 한 시각을 거꾸로 돌리지 마세요. 서술(낮/밤, 식사 시간, 계절)은 현재 시각과 어긋나지 않게 하세요.';
  }

  static String _quests(PluginState state) {
    final active = state.activeQuests;
    final done = state.doneQuests;
    final buffer = StringBuffer('[퀘스트]\n진행 중:');
    if (active.isEmpty) {
      buffer.write(' (없음)');
    } else {
      for (final q in active) {
        buffer.write('\n- ${q.title}');
      }
    }
    if (done.isNotEmpty) {
      buffer.write('\n완료: ${done.map((q) => q.title).join(', ')}');
    }
    buffer
      ..write('\n- 이야기 흐름상 플레이어가 새로 해야 할 일이 생기면 [QUEST add="이모지 하나 + 짧은 목표"]를 붙이세요. ')
      ..write('예: [QUEST add="🏰 길드 접수원에게 모험가 등록하기"]. 한 응답에 많아야 1~2개, 진행 중인 퀘스트는 5개 이하로 유지하세요.')
      ..write('\n- 진행 중인 퀘스트를 이야기 속에서 달성했다면 [QUEST done="퀘스트 제목 그대로"]를 붙이세요.')
      ..write('\n- 더 이상 이룰 수 없게 된 퀘스트는 [QUEST remove="퀘스트 제목 그대로"]로 지우세요.');
    return buffer.toString();
  }

  static String _tierList(TierListState tierList) {
    final buffer = StringBuffer('[티어 리스트${tierList.title.trim().isEmpty ? '' : ': ${tierList.title.trim()}'}]');
    if (tierList.criteria.trim().isNotEmpty) buffer.write('\n기준: ${tierList.criteria.trim()}');
    buffer.write('\n티어(높은 순): ${tierList.tiers.join(' > ')}');
    buffer.write('\n현재 배치:');
    for (final tier in tierList.tiers) {
      final members = tierList.placements.entries.where((e) => e.value == tier).map((e) => e.key).toList();
      buffer.write('\n- $tier: ${members.isEmpty ? '(없음)' : members.join(', ')}');
    }
    buffer
      ..write('\n- 이야기 속 사건과 대화로 인물의 위상이 기준에 따라 바뀌면 [TIER name="인물 이름" tier="티어 이름"]을 붙이세요. ')
      ..write('티어 이름은 위 목록에 있는 것만 쓰고, 인물 이름은 위에 적힌 그대로 쓰세요. 플레이어는 $pluginUserToken로 씁니다.')
      ..write('\n- 승급/강등은 납득할 만한 계기가 있을 때만, 대개 한 번에 한 단계씩 하세요.');
    return buffer.toString();
  }

  static String _loveline(List<LovePair> love) {
    final buffer = StringBuffer('[러브라인]\n현재 관계(호감도 0~100):');
    if (love.isEmpty) {
      buffer.write(' (아직 없음)');
    } else {
      for (final pair in love) {
        final relation = pair.relation.trim().isEmpty ? '' : '${pair.relation.trim()}, ';
        buffer.write('\n- ${pair.a} ↔ ${pair.b}: $relation호감도 ${pair.score}');
      }
    }
    buffer
      ..write('\n- 이야기 흐름에 따라 두 인물의 관계가 변하면 [LOVE a="인물1" b="인물2" relation="관계를 나타내는 짧은 말" score=0~100]을 ')
      ..write('붙이세요. 새로운 쌍을 추가할 수도 있습니다. 플레이어는 $pluginUserToken로 씁니다.')
      ..write('\n- 호감도는 한 응답에 많아야 10 정도만 움직이고, 관계 이름은 큰 계기가 있을 때만 바꾸세요.');
    return buffer.toString();
  }

  static String _suddenEvent(PlotPluginSettings settings, SuddenEventState? event) {
    if (event != null && event.isActive) {
      final owner = event.character.trim().isEmpty ? '' : '${event.character.trim()}의 ';
      final condition = event.isDown ? '${event.target} 이하로 낮추기' : '${event.target} 이상으로 올리기';
      return '[돌발 이벤트 진행 중]\n'
          '목표: ${event.goal}\n'
          '게이지: $owner${event.gauge} 현재 ${event.value} (성공 조건: $condition)\n'
          '남은 턴: ${event.turnsLeft}턴 (이번 응답이 1턴을 소모합니다)\n'
          '- 플레이어의 직전 대답이 게이지에 어떤 영향을 주는지 공정하게 판정해, 응답 끝에 반드시 '
          '[GAUGE value=새 값 reason="게이지가 왜 움직였는지 한 문장"]을 붙이세요. 대답의 설득력과 적절성에 따라 5~25 정도 '
          '움직이고, 어설프거나 역효과가 나는 대답이면 반대 방향으로도 움직이세요.\n'
          '- 게이지가 실패 쪽 끝(${event.isDown ? 100 : 0})에 닿으면 즉시 실패입니다. 성공/실패는 앱이 판정하니 이 응답에서 '
          '결론을 미리 내리지 말고, 다음 대응을 요구하는 긴장감 있는 장면으로 끝내세요.';
    }
    if (event != null && !event.isActive) {
      final result = event.status == SuddenEventStatus.success ? '성공' : '실패';
      return '[돌발 이벤트 결과]\n'
          '방금 돌발 이벤트 "${event.goal}"이(가) $result로 끝났습니다(최종 ${event.gauge} ${event.value}). '
          '이번 응답에서 그 결과를 이야기에 분명히 반영해 캐릭터의 태도와 전개를 바꾸세요. 같은 응답에서 새 돌발 이벤트를 시작하지 마세요.';
    }
    final triggers = settings.suddenEventTriggers;
    final when = triggers.isEmpty
        ? '이야기의 긴장감이 극에 달한 결정적인 순간(들통날 위기, 설득해야 하는 순간, 위험한 대치 등)에만 드물게'
        : '이야기 중 다음 상황 중 하나가 실제로 벌어지면:\n${triggers.map((t) => '  · $t').join('\n')}\n ';
    return '[돌발 이벤트]\n'
        '- $when 돌발 이벤트를 시작하세요. 응답 끝에 '
        '[EVENT gauge="게이지 이름(예: 의심, 설득, 체력)" char="게이지 주인 이름(없으면 생략)" goal="플레이어가 이뤄야 할 목표" '
        'value=시작값 target=목표값 dir=down 또는 up turns=3~5]를 붙입니다.\n'
        '- 예: [EVENT gauge="의심" char="윤서아" goal="3턴 안에 의심도를 20 이하로 낮추기" value=65 target=20 dir=down turns=3]\n'
        '- dir=down은 게이지를 목표값 이하로 낮춰야 성공, dir=up은 목표값 이상으로 올려야 성공입니다. 시작값과 목표값은 30 이상 떨어지게 잡으세요.\n'
        '- 이벤트를 시작한 응답은 플레이어가 대응해야 할 긴박한 상황을 제시하며 끝내세요. 한 번 끝난 뒤 곧바로 또 시작하지 마세요.';
  }

  static String _dice(PlotPluginSettings settings, {required bool eventActive}) {
    final when = settings.diceFrequency == DiceFrequency.frequent
        ? '결과가 불확실한 행동(공격, 회피, 잠입, 설득, 탐색 등)을 플레이어가 시도할 때마다 비교적 자주'
        : '스토리의 핵심 분기점이나 위기 상황처럼 결과가 이야기를 크게 바꾸는 결정적인 순간에만';
    final buffer = StringBuffer('[주사위 판정]\n')
      ..write('- $when 20면체 주사위 판정을 요청하세요. 성패를 임의로 정해 서술하지 말고, 응답 끝에 ')
      ..write('[DICE goal="시도의 목표를 짧게" target=성공 기준(8~18) bonus=보정치(-3~5) reason="보정치의 근거(없으면 생략)"]를 붙입니다.\n')
      ..write('- 주사위 눈 + 보정치가 성공 기준 이상이면 성공, 눈이 20이면 대성공, 1이면 대실패입니다. 어려운 행동일수록 기준을 높이고, ')
      ..write('캐릭터의 능력·도구·상황이 유리하면 보정치를 주세요.\n')
      ..write('- 이 태그를 붙인 응답에서는 그 행동을 시도하기 직전까지만 서술하고 결과는 쓰지 마세요. 한 응답에 주사위는 하나만 요청하세요.\n')
      ..write('- 플레이어 메시지가 "$diceResultMarker"로 시작하면 주사위 판정 결과입니다. 그 결과(특히 대성공/대실패)에 맞춰 극적으로 이야기를 이어가세요.');
    if (eventActive) buffer.write('\n- 지금은 돌발 이벤트가 진행 중이니 주사위 판정을 요청하지 마세요.');
    return buffer.toString();
  }

  static String _ending() {
    return '[엔딩 제안]\n'
        '- 이야기가 자연스럽게 하나의 결말(목표의 달성, 관계의 완성, 돌이킬 수 없는 파국 등)에 다다랐다고 판단될 때만 응답 끝에 [ENDING]을 붙이세요. '
        '이야기가 아직 진행 중이거나 갈등이 남아 있으면 절대 붙이지 마세요.';
  }
}
