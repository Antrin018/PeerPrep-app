import 'package:flutter/material.dart';
import '../../data/mock/mock_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/motion.dart';
import '../../widgets/style_kit.dart';

const _blue = Color(0xFF0085F0);
const _brightBlue = Color(0xFF5AC8FF);
const _lastWithdrawn = '28 JUN 2026';
const _days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

/// Only Mon..currentDay count for the in-progress current week.
List<int> _weekDays(int w) => w == currentWeek
    ? monthlyIncome[w].sublist(0, currentDay + 1)
    : monthlyIncome[w];
int _weekTotal(int w) => _weekDays(w).fold(0, (a, b) => a + b);
int get _grandTotal =>
    [for (var w = 0; w <= currentWeek; w++) _weekTotal(w)].fold(0, (a, b) => a + b);

/// Retro withdrawal statement popup — bill header, expandable weekly earnings
/// timeline, withdraw / cancel, then a processing → done flow.
void showWithdrawDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      backgroundColor: Colors.transparent,
      child: const _WithdrawBody(),
    ),
  );
}

class _WithdrawBody extends StatefulWidget {
  const _WithdrawBody();

  @override
  State<_WithdrawBody> createState() => _WithdrawBodyState();
}

enum _Phase { bill, processing, done }

class _WithdrawBodyState extends State<_WithdrawBody>
    with SingleTickerProviderStateMixin {
  int? _expanded = currentWeek;
  _Phase _phase = _Phase.bill;

  late final _proc = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        setState(() => _phase = _Phase.done);
      }
    });

  @override
  void dispose() {
    _proc.dispose();
    super.dispose();
  }

  void _withdraw() {
    setState(() => _phase = _Phase.processing);
    _proc.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border.all(color: scheme.onSurface, width: 1.5),
      ),
      child: switch (_phase) {
        _Phase.bill => _bill(scheme),
        _Phase.processing => _processing(scheme),
        _Phase.done => _done(scheme),
      },
    );
  }

  // ── Bill ──
  Widget _bill(ColorScheme scheme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _strip(scheme, 'WITHDRAWAL STATEMENT', '№ ${1000 + _grandTotal % 9000}'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            children: [
              _line(context, 'LAST WITHDRAWN', _lastWithdrawn),
              const SizedBox(height: 8),
              _line(context, 'AVAILABLE NOW', '₹${comma(_grandTotal)}',
                  color: _blue, big: true),
            ],
          ),
        ),
        Container(height: 1.5, color: scheme.onSurface),
        // Weekly earnings timeline (expandable).
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              children: [
                for (var w = 0; w <= currentWeek; w++) _weekTile(scheme, w),
              ],
            ),
          ),
        ),
        Container(height: 1.5, color: scheme.onSurface),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Row(
            children: [
              Expanded(
                child: RetroButton('Cancel',
                    filled: false,
                    height: 46,
                    onTap: () => Navigator.of(context).pop()),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RetroButton('Withdraw',
                    height: 46, shadowColor: _blue, onTap: _withdraw),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _weekTile(ColorScheme scheme, int w) {
    final open = _expanded == w;
    final current = w == currentWeek;
    final total = _weekTotal(w);
    final days = _weekDays(w);
    final tile = Stack(
      children: [
        // Connecting rail line + node, fills the (animating) tile height.
        Positioned.fill(
          child: CustomPaint(
            painter: _RailPainter(
              line: scheme.onSurface.withValues(alpha: 0.6),
              nodeFill: current
                  ? _brightBlue
                  : (open ? scheme.onSurface : scheme.surface),
              border: scheme.onSurface,
              first: w == 0,
              last: w == currentWeek,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 42),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _expanded = open ? null : w),
                child: SizedBox(
                  height: 44,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: Row(
                      children: [
                        Text('WEEK ${w + 1}${current ? '  · THIS WEEK' : ''}',
                            style: AppTheme.label(context,
                                size: 10, weight: FontWeight.w700)),
                        const Spacer(),
                        Text('₹${comma(total)}',
                            style: AppTheme.data(context,
                                size: 13,
                                weight: FontWeight.w700,
                                color: current ? _blue : scheme.onSurface)),
                        const SizedBox(width: 6),
                        AnimatedRotation(
                          turns: open ? 0.5 : 0,
                          duration: const Duration(milliseconds: 260),
                          child: Icon(Icons.expand_more,
                              size: 18, color: scheme.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 260),
                sizeCurve: Curves.easeInOut,
                firstCurve: Curves.easeInOut,
                secondCurve: Curves.easeInOut,
                crossFadeState: open
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                firstChild: const SizedBox(width: double.infinity, height: 0),
                secondChild: Padding(
                  padding: const EdgeInsets.only(right: 14, top: 2, bottom: 12),
                  child: Column(
                    children: [
                      for (var d = 0; d < days.length; d++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              Text(_days[d],
                                  style: AppTheme.label(context, size: 9)),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8),
                                  child: DottedRule(
                                      color: scheme.muted
                                          .withValues(alpha: 0.5)),
                                ),
                              ),
                              Text('₹${comma(days[d])}',
                                  style: AppTheme.data(context,
                                      size: 11.5, weight: FontWeight.w600)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    // Keep a thin separator between weeks (in addition to the rail line).
    return Column(
      children: [
        tile,
        if (w < currentWeek)
          Container(height: 1, color: scheme.onSurface.withValues(alpha: 0.2)),
      ],
    );
  }

  // ── Processing ──
  Widget _processing(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedBuilder(
            animation: _proc,
            builder: (context, _) {
              final dots = '.' * (1 + (_proc.value * 6).floor() % 3);
              return Text('PROCESSING$dots',
                  textAlign: TextAlign.center,
                  style: AppTheme.data(context,
                      size: 16, weight: FontWeight.w700, letterSpacing: 2));
            },
          ),
          const SizedBox(height: 20),
          // Segmented fill bar.
          SizedBox(
            height: 16,
            child: LayoutBuilder(builder: (context, c) {
              const cells = 14;
              return AnimatedBuilder(
                animation: _proc,
                builder: (context, _) {
                  final lit = (_proc.value * cells).ceil();
                  return Row(
                    children: [
                      for (var i = 0; i < cells; i++) ...[
                        if (i > 0) const SizedBox(width: 3),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: i < lit ? _blue : Colors.transparent,
                              border: Border.all(
                                  color: scheme.onSurface, width: 1.2),
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              );
            }),
          ),
          const SizedBox(height: 16),
          Text('₹${comma(_grandTotal)} → BANK ····4291',
              textAlign: TextAlign.center,
              style: AppTheme.label(context, size: 9.5)),
        ],
      ),
    );
  }

  // ── Done ──
  Widget _done(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.check_circle, size: 56, color: _blue),
          const SizedBox(height: 16),
          Text('WITHDRAWN',
              textAlign: TextAlign.center,
              style: AppTheme.data(context,
                  size: 16, weight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 6),
          Text('₹${comma(_grandTotal)} is on its way to your bank.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: scheme.muted)),
          const SizedBox(height: 24),
          RetroButton('Done',
              height: 48, onTap: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }

  // ── bits ──
  Widget _strip(ColorScheme scheme, String title, String trailing) {
    return Container(
      color: scheme.onSurface,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        children: [
          Text(title,
              style: AppTheme.label(context,
                  size: 10, weight: FontWeight.w700, color: scheme.surface)),
          const Spacer(),
          Text(trailing,
              style: AppTheme.label(context,
                  size: 10, weight: FontWeight.w700, color: _brightBlue)),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, String label, String value,
      {Color? color, bool big = false}) {
    return Row(
      children: [
        Text(label, style: AppTheme.label(context, size: 9.5)),
        const Spacer(),
        Text(value,
            style: AppTheme.data(context,
                size: big ? 18 : 13, weight: FontWeight.w700, color: color)),
      ],
    );
  }
}

/// Vertical rail line + square node for the weekly timeline. Fills the tile
/// so the line grows/shrinks as the tile expands/collapses.
class _RailPainter extends CustomPainter {
  _RailPainter({
    required this.line,
    required this.nodeFill,
    required this.border,
    required this.first,
    required this.last,
  });

  final Color line, nodeFill, border;
  final bool first, last;
  static const _x = 22.0, _y = 22.0, _r = 5.5;

  @override
  void paint(Canvas canvas, Size size) {
    final top = first ? _y : 0.0;
    final bottom = last ? _y : size.height;
    if (bottom > top) {
      canvas.drawLine(Offset(_x, top), Offset(_x, bottom),
          Paint()..color = line..strokeWidth = 1.5);
    }
    final rect = Rect.fromCenter(center: const Offset(_x, _y), width: _r * 2, height: _r * 2);
    canvas.drawRect(rect, Paint()..color = nodeFill);
    canvas.drawRect(
        rect,
        Paint()
          ..color = border
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant _RailPainter old) =>
      old.nodeFill != nodeFill ||
      old.first != first ||
      old.last != last ||
      old.line != line;
}
