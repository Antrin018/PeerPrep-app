import 'package:flutter/material.dart';
import '../../data/mock/mock_data.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/motion.dart';
import '../../widgets/style_kit.dart';
import 'withdraw.dart';

const _brightBlue = Color(0xFF5AC8FF);
const _deepBlue = Color(0xFF0085F0);
const _days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

/// Tutor studio — Greetings header + earnings/bell, tutor ID card, overall
/// stat tiles, next class today, then this-month daily income analytics.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Most recent upcoming class scheduled for today, if any.
    final todayClasses = myClasses
        .where((c) => c.upcoming && c.when.startsWith('Today'))
        .toList();
    final nextClass = todayClasses.isEmpty ? null : todayClasses.first;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Entrance(
              child: ScreenHeader(
                'Greetings,',
                titleStyle: AppTheme.motto(context, size: 36).copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _StudioBell(),
                    const SizedBox(width: 4),
                    _EarningsPill(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Entrance(
              index: 1,
              child: RetroIdCard(
                idLabel: 'PEERPREP TUTOR ID',
                name: 'Ananya Iyer',
                role: 'TUTOR  ·  VERIFIED',
                detail: 'MATHEMATICS  ·  250 CR/HR',
              ),
            ),
            const SizedBox(height: 18),
            const Entrance(index: 2, child: _OverallStats()),
            const SizedBox(height: 18),
            if (nextClass != null) ...[
              Entrance(
                index: 3,
                child: _NextClass(data: nextClass, sessions: todaySessions),
              ),
              const SizedBox(height: 18),
            ],
            Entrance(
              index: 4,
              child: RetroPanel(
                title: 'INCOME · THIS MONTH',
                trailing: 'BY DAY',
                padding: const EdgeInsets.fromLTRB(12, 16, 14, 12),
                child: const _IncomeTrend(),
              ),
            ),
            const SizedBox(height: 24),
            Entrance(
              index: 5,
              child: RetroButton(
                'Withdraw earnings',
                shadowColor: Theme.of(context).colorScheme.primary,
                onTap: () => showWithdrawDialog(context),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

/// Overall (all-time) stats — three separate tiles with a coloured top stripe.
class _OverallStats extends StatelessWidget {
  const _OverallStats();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const items = [
      (value: '214', label: 'STUDENTS'),
      (value: '★ 4.9', label: 'RATING'),
      (value: '96', label: 'CLASSES'),
    ];
    final colors = [scheme.primary, scheme.violet, _brightBlue];
    return Row(
      children: [
        for (final (i, s) in items.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: scheme.onSurface, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(height: 5, color: colors[i]),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.value,
                          style: AppTheme.data(
                            context,
                            size: 20,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(s.label, style: AppTheme.label(context, size: 8)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Today's agenda — the upcoming class plus any 1:1 sessions booked for today,
/// stacked in one bordered card, each separated by a hard line.
class _NextClass extends StatelessWidget {
  const _NextClass({required this.data, required this.sessions});
  final ({
    String uuid,
    String title,
    String when,
    int booked,
    int capacity,
    bool upcoming,
    List<String> summary
  }) data;
  final List<SessionRequest> sessions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final classTime = data.when.split(', ').last;
    // White card, black border — black label strip over the info.
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border.all(color: scheme.onSurface, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: scheme.onSurface,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Text(
                  'UPCOMING TODAY',
                  style: AppTheme.label(
                    context,
                    size: 9,
                    weight: FontWeight.w700,
                    color: scheme.surface,
                  ),
                ),
                const Spacer(),
                Text(
                  '${sessions.length + 1} SCHEDULED',
                  style: AppTheme.data(
                    context,
                    size: 9.5,
                    weight: FontWeight.w700,
                    color: _brightBlue,
                  ),
                ),
              ],
            ),
          ),
          // The class.
          _agendaRow(
            context,
            scheme,
            eyebrow: 'CLASS · ${classTime.toUpperCase()}',
            title: data.title,
            detail: '${data.booked}/${data.capacity} BOOKED',
            onStart: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Starting "${data.title}"…')),
            ),
          ),
          // Today's 1:1 sessions, each below a hard divider.
          for (final s in sessions) ...[
            Container(height: 1.5, color: scheme.onSurface),
            _agendaRow(
              context,
              scheme,
              eyebrow: '1:1 SESSION · ${s.when.split(', ').last.toUpperCase()}',
              title: s.topic,
              detail: 'WITH ${s.student.toUpperCase()} · ${s.minutes} MIN',
              onStart: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Starting session with ${s.student}…')),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _agendaRow(
    BuildContext context,
    ColorScheme scheme, {
    required String eyebrow,
    required String title,
    required String detail,
    required VoidCallback onStart,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 13, 12, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eyebrow,
                    style: AppTheme.label(context,
                        size: 8.5, weight: FontWeight.w700, color: _deepBlue)),
                const SizedBox(height: 5),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(detail, style: AppTheme.label(context, size: 8.5)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          RetroButton(
            'Start',
            height: 44,
            bordered: false,
            shadowColor: const Color(0xFF0085F0),
            onTap: onStart,
          ),
        ],
      ),
    );
  }
}

/// This-month income analytics — one line per week over the days, with axes,
/// gridlines and value labels. Current week blue; today a light-blue node.
class _IncomeTrend extends StatelessWidget {
  const _IncomeTrend();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 168,
          child: CustomPaint(
            size: Size.infinite,
            painter: _TrendPainter(
              weeks: monthlyIncome,
              curWeek: currentWeek,
              curDay: currentDay,
              ink: scheme.onSurface,
              blue: scheme.primary,
              light: scheme.onSurface, // today node/drop in black
              labelStyle: AppTheme.data(context, size: 8, color: scheme.muted),
              valueStyle: AppTheme.data(
                context,
                size: 11,
                weight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            for (var w = 0; w < monthlyIncome.length; w++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    color: w == currentWeek
                        ? scheme.primary
                        : scheme.onSurface.withValues(alpha: 0.32),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    w == currentWeek ? 'W${w + 1} · THIS WEEK' : 'W${w + 1}',
                    style: AppTheme.label(context, size: 8.5),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.weeks,
    required this.curWeek,
    required this.curDay,
    required this.ink,
    required this.blue,
    required this.light,
    required this.labelStyle,
    required this.valueStyle,
  });

  final List<List<int>> weeks;
  final int curWeek, curDay;
  final Color ink, blue, light;
  final TextStyle labelStyle, valueStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final maxV = weeks
        .expand((w) => w)
        .fold<int>(1, (m, v) => v > m ? v : m)
        .toDouble();
    const leftPad = 32.0, rightPad = 8.0, topPad = 20.0, bottomPad = 18.0;
    final plotW = size.width - leftPad - rightPad;
    final top = topPad, bottom = size.height - bottomPad;

    double x(int i) => leftPad + (i / (_days.length - 1)) * plotW;
    double y(num v) => top + (1 - v / maxV) * (bottom - top);

    final grid = Paint()
      ..color = ink.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    final axis = Paint()
      ..color = ink
      ..strokeWidth = 1.4;

    // Horizontal gridlines + y labels (0, half, max).
    for (final frac in const [0.0, 0.5, 1.0]) {
      final v = maxV * frac;
      final yy = y(v);
      canvas.drawLine(
        Offset(leftPad, yy),
        Offset(size.width - rightPad, yy),
        frac == 0 ? axis : grid,
      );
      _text(
        canvas,
        v.round().toString(),
        Offset(leftPad - 5, yy),
        alignRight: true,
        vCenter: true,
      );
    }
    // Y axis + x labels.
    canvas.drawLine(Offset(leftPad, top), Offset(leftPad, bottom), axis);
    for (var i = 0; i < _days.length; i++) {
      _text(canvas, _days[i], Offset(x(i), bottom + 4), hCenter: true);
    }

    void series(List<int> vals, int last, Color color, double width) {
      final p = Paint()
        ..color = color
        ..strokeWidth = width
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(x(0), y(vals[0]));
      for (var i = 1; i <= last; i++) {
        path.lineTo(x(i), y(vals[i]));
      }
      canvas.drawPath(path, p);
    }

    void nodes(List<int> vals, int last, Color color, double r) {
      for (var i = 0; i <= last; i++) {
        final c = Offset(x(i), y(vals[i]));
        canvas.drawRect(
          Rect.fromCenter(center: c, width: r * 2, height: r * 2),
          Paint()..color = color,
        );
      }
    }

    // Past weeks (muted lines + grey square nodes).
    final muted = ink.withValues(alpha: 0.3);
    final mutedNode = ink.withValues(alpha: 0.45);
    for (var w = 0; w < weeks.length; w++) {
      if (w == curWeek) continue;
      series(weeks[w], _days.length - 1, muted, 1.2);
      nodes(weeks[w], _days.length - 1, mutedNode, 3);
    }

    // Current week (blue), up to today.
    series(weeks[curWeek], curDay, blue, 1.8);
    nodes(weeks[curWeek], curDay - 1 < 0 ? -1 : curDay - 1, blue, 3);

    // Today node (light blue) + drop line + value.
    final today = Offset(x(curDay), y(weeks[curWeek][curDay]));
    canvas.drawLine(
      today,
      Offset(today.dx, bottom),
      Paint()
        ..color = light
        ..strokeWidth = 1.2,
    );
    canvas.drawRect(
      Rect.fromCenter(center: today, width: 10, height: 10),
      Paint()..color = light,
    );
    final tp = TextPainter(
      text: TextSpan(text: '${weeks[curWeek][curDay]} CR', style: valueStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    var tx = today.dx + 8;
    if (tx + tp.width > size.width) tx = today.dx - tp.width - 8;
    tp.paint(canvas, Offset(tx, today.dy - tp.height - 5));
  }

  void _text(
    Canvas canvas,
    String s,
    Offset at, {
    bool alignRight = false,
    bool hCenter = false,
    bool vCenter = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    var dx = at.dx;
    if (alignRight) dx -= tp.width;
    if (hCenter) dx -= tp.width / 2;
    var dy = at.dy;
    if (vCenter) dy -= tp.height / 2;
    tp.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) =>
      old.curWeek != curWeek || old.curDay != curDay;
}

/// Coin earnings pill — violet coin + overall earnings.
class _EarningsPill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.onSurface, width: 1.5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.monetization_on_outlined, size: 17, color: scheme.violet),
          const SizedBox(width: 5),
          CountUp(
            tutorBalance,
            style: AppTheme.data(context, size: 13, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Notification bell — pending requests badge.
class _StudioBell extends StatelessWidget {
  const _StudioBell();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = sessionRequests.length;
    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$count pending request(s)'))),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: scheme.onSurface, width: 1.5),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              count > 0 ? Icons.notifications : Icons.notifications_none,
              size: 18,
              color: count > 0 ? scheme.primary : scheme.muted,
            ),
            if (count > 0)
              const Positioned(
                top: 8,
                right: 8,
                child: SizedBox(
                  width: 6,
                  height: 6,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _brightBlue,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
