import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/plugins/plot_plugin_settings.dart';
import '../../data/plugins/plugin_state.dart';
import '../../data/theme/palette_scope.dart';
import '../../l10n/app_localizations.dart';

/// 주사위 판정 카드의 테마별 색감.
class DiceThemeStyle {
  const DiceThemeStyle({
    required this.gradient,
    required this.accent,
    required this.text,
    required this.subText,
    required this.panel,
    required this.button,
    required this.buttonText,
    required this.icon,
  });

  final List<Color> gradient;
  final Color accent;
  final Color text;
  final Color subText;
  final Color panel;
  final Color button;
  final Color buttonText;
  final IconData icon;

  static DiceThemeStyle of(DiceTheme theme) {
    switch (theme) {
      case DiceTheme.basic:
        return const DiceThemeStyle(
          gradient: [Color(0xFF1E1B2E), Color(0xFF2B2545)],
          accent: Color(0xFF9B8CFF),
          text: Color(0xFFF2F0FF),
          subText: Color(0xFFB7B0D9),
          panel: Color(0x33FFFFFF),
          button: Color(0xFF6C5CE7),
          buttonText: Colors.white,
          icon: Icons.casino_outlined,
        );
      case DiceTheme.schoolDesk:
        return const DiceThemeStyle(
          gradient: [Color(0xFF2F4A3A), Color(0xFF4A3526)],
          accent: Color(0xFFF2D26B),
          text: Color(0xFFFFF8E7),
          subText: Color(0xFFD9CDB0),
          panel: Color(0x33000000),
          button: Color(0xFFC98B3E),
          buttonText: Color(0xFF2A1C10),
          icon: Icons.edit_note,
        );
      case DiceTheme.space:
        return const DiceThemeStyle(
          gradient: [Color(0xFF04101F), Color(0xFF0B2C4D)],
          accent: Color(0xFF4FE3E8),
          text: Color(0xFFE8FBFF),
          subText: Color(0xFF9CC6D6),
          panel: Color(0x3314586B),
          button: Color(0xFF0D5A8C),
          buttonText: Colors.white,
          icon: Icons.rocket_launch_outlined,
        );
      case DiceTheme.occult:
        return const DiceThemeStyle(
          gradient: [Color(0xFF12060F), Color(0xFF3A0B24)],
          accent: Color(0xFFE0455F),
          text: Color(0xFFF7E6EA),
          subText: Color(0xFFC59AA5),
          panel: Color(0x33000000),
          button: Color(0xFF8E1B35),
          buttonText: Colors.white,
          icon: Icons.auto_awesome,
        );
      case DiceTheme.pancakeButter:
        return const DiceThemeStyle(
          gradient: [Color(0xFFFFF1CC), Color(0xFFF2C96D)],
          accent: Color(0xFFB4621B),
          text: Color(0xFF4A2A10),
          subText: Color(0xFF8A5E33),
          panel: Color(0x33FFFFFF),
          button: Color(0xFFB4621B),
          buttonText: Colors.white,
          icon: Icons.breakfast_dining_outlined,
        );
      case DiceTheme.romanticRose:
        return const DiceThemeStyle(
          gradient: [Color(0xFF3A0F24), Color(0xFF7A2149)],
          accent: Color(0xFFFF9EC0),
          text: Color(0xFFFFEEF4),
          subText: Color(0xFFE6B3C6),
          panel: Color(0x33FFFFFF),
          button: Color(0xFFD94C84),
          buttonText: Colors.white,
          icon: Icons.local_florist_outlined,
        );
    }
  }
}

/// 플러그인 관련 지역화 문구 모음.
class PluginLabels {
  static String diceTheme(AppLocalizations l10n, DiceTheme theme) {
    switch (theme) {
      case DiceTheme.basic:
        return l10n.diceThemeBasic;
      case DiceTheme.schoolDesk:
        return l10n.diceThemeSchoolDesk;
      case DiceTheme.space:
        return l10n.diceThemeSpace;
      case DiceTheme.occult:
        return l10n.diceThemeOccult;
      case DiceTheme.pancakeButter:
        return l10n.diceThemePancakeButter;
      case DiceTheme.romanticRose:
        return l10n.diceThemeRomanticRose;
    }
  }

  static String diceOutcome(AppLocalizations l10n, DiceOutcome outcome) {
    switch (outcome) {
      case DiceOutcome.criticalSuccess:
        return l10n.pluginDiceCriticalSuccess;
      case DiceOutcome.success:
        return l10n.pluginDiceSuccess;
      case DiceOutcome.failure:
        return l10n.pluginDiceFailure;
      case DiceOutcome.criticalFailure:
        return l10n.pluginDiceCriticalFailure;
    }
  }

  static String signed(int value) => value >= 0 ? '+$value' : '$value';

  /// 주사위 결과를 받아들일 때 채팅에 보내는 메시지(첫 글자는 AI가 알아보는 표시).
  static String diceResultMessage(AppLocalizations l10n, DiceRequestState dice, String marker) {
    return '$marker ${l10n.pluginDiceResultMessage(
      dice.goal,
      diceOutcome(l10n, dice.outcome!),
      dice.roll!,
      signed(dice.bonus),
      dice.total!,
      dice.target,
    )}';
  }

  static String notice(AppLocalizations l10n, PluginNotice notice, String Function(String) displayName) {
    switch (notice.type) {
      case PluginNoticeType.eventStart:
        return l10n.pluginNoticeEventStart;
      case PluginNoticeType.eventSuccess:
        return l10n.pluginNoticeEventSuccess(notice.arg(0));
      case PluginNoticeType.eventFail:
        return l10n.pluginNoticeEventFail(notice.arg(0));
      case PluginNoticeType.tierUp:
        return l10n.pluginNoticeTierUp(displayName(notice.arg(0)), notice.arg(1), notice.arg(2));
      case PluginNoticeType.tierDown:
        return l10n.pluginNoticeTierDown(displayName(notice.arg(0)), notice.arg(1), notice.arg(2));
      case PluginNoticeType.tierPlaced:
        return l10n.pluginNoticeTierPlaced(displayName(notice.arg(0)), notice.arg(1));
      case PluginNoticeType.questAdded:
        return l10n.pluginNoticeQuestAdded(notice.arg(0));
      case PluginNoticeType.questDone:
        return l10n.pluginNoticeQuestDone(notice.arg(0));
      case PluginNoticeType.loveChanged:
        final relation = notice.arg(2).isEmpty ? notice.arg(3) : '${notice.arg(2)} → ${notice.arg(3)}';
        return l10n.pluginNoticeLoveChanged(displayName(notice.arg(0)), displayName(notice.arg(1)), relation);
    }
  }

  static IconData noticeIcon(PluginNoticeType type) {
    switch (type) {
      case PluginNoticeType.eventStart:
        return Icons.priority_high;
      case PluginNoticeType.eventSuccess:
        return Icons.check_circle_outline;
      case PluginNoticeType.eventFail:
        return Icons.cancel_outlined;
      case PluginNoticeType.tierUp:
        return Icons.trending_up;
      case PluginNoticeType.tierDown:
        return Icons.trending_down;
      case PluginNoticeType.tierPlaced:
        return Icons.leaderboard_outlined;
      case PluginNoticeType.questAdded:
        return Icons.flag_outlined;
      case PluginNoticeType.questDone:
        return Icons.task_alt;
      case PluginNoticeType.loveChanged:
        return Icons.favorite_border;
    }
  }

  static String clockTime(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  /// 달력·시계의 날짜 줄. 표시 항목 설정에 따라 연도/월일/요일을 골라 붙인다.
  static String clockDate(BuildContext context, DateTime time, PlotPluginSettings settings) {
    final locale = Localizations.localeOf(context).languageCode;
    final parts = <String>[];
    if (settings.clockShowYear && settings.clockShowMonthDay) {
      parts.add(DateFormat.yMMMd(locale).format(time));
    } else if (settings.clockShowMonthDay) {
      parts.add(DateFormat.MMMd(locale).format(time));
    } else if (settings.clockShowYear) {
      parts.add(DateFormat.y(locale).format(time));
    }
    if (settings.clockShowWeekday) parts.add('(${DateFormat.E(locale).format(time)})');
    return parts.join(' ');
  }
}

/// 플러그인 이름 옆 (?) 아이콘을 누르면 뜨는 설명 시트.
class PluginHelpSheet {
  static Future<void> show(BuildContext context, {required String title, required String body}) {
    final p = PaletteScope.of(context);
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.8),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: p.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                for (final paragraph in body.split('\n\n')) ...[
                  _HelpParagraph(paragraph),
                  const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HelpParagraph extends StatelessWidget {
  const _HelpParagraph(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    final lines = text.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: lines[i].startsWith('• ')
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('•  ', style: TextStyle(color: p.textSecondary, fontSize: 13.5, height: 1.5)),
                      Expanded(
                        child: Text(lines[i].substring(2),
                            style: TextStyle(color: p.textSecondary, fontSize: 13.5, height: 1.5)),
                      ),
                    ],
                  )
                : Text(
                    lines[i],
                    style: i == 0 && lines.length > 1
                        ? TextStyle(color: p.textPrimary, fontSize: 15.5, fontWeight: FontWeight.bold, height: 1.5)
                        : TextStyle(color: p.textSecondary, fontSize: 13.5, height: 1.5),
                  ),
          ),
      ],
    );
  }
}

/// 20면체 주사위 모양. 육각형 외곽선 안에 삼각면을 그리고 가운데 숫자를 얹는다.
class D20Face extends StatelessWidget {
  const D20Face({super.key, required this.value, required this.color, required this.textColor, this.size = 88});

  final int? value;
  final Color color;
  final Color textColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _D20Painter(color),
        child: Center(
          child: Text(
            value?.toString() ?? '20',
            style: TextStyle(
              color: value == null ? textColor.withValues(alpha: 0.45) : textColor,
              fontSize: size * 0.3,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _D20Painter extends CustomPainter {
  _D20Painter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final outer = [for (var i = 0; i < 6; i++) c + Offset.fromDirection(-pi / 2 + i * pi / 3, r)];
    final inner = [for (var i = 0; i < 3; i++) c + Offset.fromDirection(-pi / 2 + i * 2 * pi / 3, r * 0.52)];
    final fill = Paint()..color = color.withValues(alpha: 0.18);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;
    final hex = Path()..addPolygon(outer, true);
    canvas.drawPath(hex, fill);
    canvas.drawPath(hex, stroke);
    canvas.drawPath(Path()..addPolygon(inner, true), stroke..strokeWidth = 1.2);
    final faint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    // 안쪽 삼각형의 꼭짓점을 바깥 꼭짓점들과 이어 d20의 면을 흉내 낸다.
    canvas.drawLine(inner[0], outer[0], faint);
    canvas.drawLine(inner[0], outer[1], faint);
    canvas.drawLine(inner[0], outer[5], faint);
    canvas.drawLine(inner[1], outer[1], faint);
    canvas.drawLine(inner[1], outer[2], faint);
    canvas.drawLine(inner[1], outer[3], faint);
    canvas.drawLine(inner[2], outer[3], faint);
    canvas.drawLine(inner[2], outer[4], faint);
    canvas.drawLine(inner[2], outer[5], faint);
  }

  @override
  bool shouldRepaint(_D20Painter oldDelegate) => oldDelegate.color != color;
}

/// 채팅에 붙는 주사위 판정 카드(플롯 편집의 테마 미리보기에도 쓴다).
///
/// [onRoll]은 실제 주사위 값을 정해 저장하는 호출부의 콜백이다. 카드는 그 사이 눈금을 빠르게
/// 바꾸는 굴림 연출만 한다. [onAccept]가 null이면(지난 턴이거나 생성 중) 결과로 이어가기를 숨긴다.
class DiceCheckCard extends StatefulWidget {
  const DiceCheckCard({
    super.key,
    required this.dice,
    required this.theme,
    this.onRoll,
    this.onAccept,
    this.skipped = false,
  });

  final DiceRequestState dice;
  final DiceTheme theme;
  final Future<void> Function()? onRoll;
  final VoidCallback? onAccept;

  /// 굴리지 않은 채 다음 대화로 넘어간 지난 판정인지.
  final bool skipped;

  @override
  State<DiceCheckCard> createState() => _DiceCheckCardState();
}

class _DiceCheckCardState extends State<DiceCheckCard> with SingleTickerProviderStateMixin {
  final _random = Random();
  Timer? _ticker;
  int? _rollingFace;
  late final AnimationController _spin =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void dispose() {
    _ticker?.cancel();
    _spin.dispose();
    super.dispose();
  }

  Future<void> _roll() async {
    final onRoll = widget.onRoll;
    if (onRoll == null || _rollingFace != null) return;
    setState(() => _rollingFace = _random.nextInt(20) + 1);
    _ticker = Timer.periodic(const Duration(milliseconds: 70), (_) {
      if (mounted) setState(() => _rollingFace = _random.nextInt(20) + 1);
    });
    _spin.forward(from: 0);
    await Future.wait([onRoll(), Future<void>.delayed(const Duration(milliseconds: 900))]);
    _ticker?.cancel();
    if (mounted) setState(() => _rollingFace = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = DiceThemeStyle.of(widget.theme);
    final dice = widget.dice;
    final rolling = _rollingFace != null;
    final outcome = rolling ? null : dice.outcome;
    final outcomeColor = outcome == null
        ? style.text
        : outcome.isSuccess
            ? const Color(0xFF5BE38A)
            : const Color(0xFFFF6B6B);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: style.gradient, begin: Alignment.topCenter, end: Alignment.bottomCenter),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: style.accent.withValues(alpha: 0.5)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(style.icon, color: style.subText, size: 14),
              const SizedBox(width: 6),
              Text(l10n.pluginDiceGoalLabel, style: TextStyle(color: style.subText, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            dice.goal,
            textAlign: TextAlign.center,
            style: TextStyle(color: style.text, fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          RotationTransition(
            turns: CurvedAnimation(parent: _spin, curve: Curves.easeOutCubic),
            child: D20Face(value: _rollingFace ?? dice.roll, color: style.accent, textColor: style.text),
          ),
          if (outcome != null) ...[
            const SizedBox(height: 10),
            Text(
              PluginLabels.diceOutcome(l10n, outcome),
              style: TextStyle(color: outcomeColor, fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Text(
              '${dice.roll} ${PluginLabels.signed(dice.bonus)} = ${dice.total}',
              style: TextStyle(color: style.subText, fontSize: 12),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: style.panel,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: style.accent.withValues(alpha: 0.25)),
            ),
            child: Column(
              children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: '${l10n.pluginDiceTargetLabel}  ', style: TextStyle(color: style.subText, fontSize: 13)),
                    TextSpan(
                      text: '${dice.target}',
                      style: TextStyle(color: style.text, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ]),
                ),
                if (dice.bonus != 0) ...[
                  Divider(color: style.accent.withValues(alpha: 0.25), height: 14),
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: '${l10n.pluginDiceBonusLabel}  ', style: TextStyle(color: style.subText, fontSize: 13)),
                      TextSpan(
                        text: PluginLabels.signed(dice.bonus),
                        style: TextStyle(color: style.text, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ]),
                  ),
                  if (dice.bonusReason.isNotEmpty)
                    Text(dice.bonusReason, style: TextStyle(color: style.subText, fontSize: 11)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (widget.skipped && dice.roll == null)
            Text(l10n.pluginDiceSkipped, style: TextStyle(color: style.subText, fontSize: 12))
          else if (!dice.resolved && widget.onRoll != null)
            Row(
              children: [
                if (dice.roll != null && widget.onAccept != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: rolling ? null : _roll,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: style.text,
                        side: BorderSide(color: style.accent.withValues(alpha: 0.6)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(l10n.pluginDiceRerollButton),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: rolling
                        ? null
                        : dice.roll == null
                            ? _roll
                            : widget.onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: style.button,
                      foregroundColor: style.buttonText,
                      disabledBackgroundColor: style.button.withValues(alpha: 0.4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      dice.roll == null ? l10n.pluginDiceRollButton : l10n.pluginDiceAcceptButton,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// 플롯 편집 > 플러그인 탭의 주사위 테마 '미리보기'.
Future<void> showDiceThemePreview(BuildContext context, DiceTheme theme) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog(
    context: context,
    builder: (dialogContext) {
      var preview = DiceRequestState(
        goal: l10n.pluginDicePreviewGoal,
        target: 14,
        bonus: 2,
        bonusReason: l10n.pluginDicePreviewBonusReason,
      );
      return StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: DiceCheckCard(
              dice: preview,
              theme: theme,
              onRoll: () async {
                final roll = Random().nextInt(20) + 1;
                await Future<void>.delayed(const Duration(milliseconds: 300));
                setDialogState(() => preview = preview.copyWith(roll: roll, rollCount: preview.rollCount + 1));
              },
              onAccept: () => Navigator.of(dialogContext).pop(),
            ),
          ),
        ),
      );
    },
  );
}
