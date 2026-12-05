import 'dart:math';

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/motion.dart';
import '../widgets/print_mark.dart';

/// Booking confirmation — your seat as a retro admit-one ticket: header
/// strip, class info, punched perforation, barcode stub.
class BookedScreen extends StatelessWidget {
  const BookedScreen({
    super.key,
    required this.headline,
    required this.title,
    required this.detail,
    required this.cost,
  });

  final String headline, title, detail;
  final int cost;

  @override
  Widget build(BuildContext context) {
    final seed = seedFrom(title);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      // Fingerprint scanner — Icons.fingerprint with a scan
                      // line sweeping across it.
                      Entrance(
                        child: Center(
                          child: SpecimenFrame(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const _FingerprintScan(size: 96),
                                const SizedBox(height: 12),
                                Text('RIDGE ${printNo(seed)} · RECORDED',
                                    style:
                                        AppTheme.label(context, size: 9.5)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      // "You're booked." — one line, centered.
                      Entrance(
                        index: 1,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(headline.replaceAll('\n', ' '),
                                textAlign: TextAlign.center,
                                style: AppTheme.editorial(context, size: 38)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Entrance(
                        index: 2,
                        child:
                            _Ticket(title: title, detail: detail, cost: cost),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Retro action buttons.
              Entrance(
                index: 3,
                child: _RetroButton(
                  label: 'ADD TO CALENDAR',
                  filled: false,
                  onTap: () {},
                ),
              ),
              const SizedBox(height: 10),
              Entrance(
                index: 4,
                child: _RetroButton(
                  label: 'DONE',
                  filled: true,
                  shadowColor: const Color(0xFF0085F0),
                  onTap: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-width hard-edged button — filled ink or outlined.
class _RetroButton extends StatelessWidget {
  const _RetroButton({
    required this.label,
    required this.onTap,
    this.filled = false,
    this.shadowColor,
  });
  final String label;
  final VoidCallback onTap;
  final bool filled;
  final Color? shadowColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final inner = Container(
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? scheme.onSurface : Colors.transparent,
        border: Border.all(color: scheme.onSurface, width: 1.5),
      ),
      child: Text(label,
          style: AppTheme.data(context,
              size: 14,
              weight: FontWeight.w700,
              letterSpacing: 1.2,
              color: filled ? scheme.surface : scheme.onSurface)),
    );
    final button = shadowColor == null
        ? inner
        : Container(
            margin: const EdgeInsets.only(right: 4, bottom: 4),
            decoration: BoxDecoration(boxShadow: [
              BoxShadow(color: shadowColor!, offset: const Offset(4, 4))
            ]),
            child: inner,
          );
    return GestureDetector(onTap: onTap, child: button);
  }
}

/// The admit-one ticket: ink header strip → class info → punched dashed
/// perforation → barcode stub.
class _Ticket extends StatelessWidget {
  const _Ticket({required this.title, required this.detail, required this.cost});
  final String title, detail;
  final int cost;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final seed = seedFrom(title);
    return Container(
      decoration: BoxDecoration(
        color: scheme.card,
        border: Border.all(color: scheme.onSurface, width: 1.5),
        boxShadow: [
          BoxShadow(color: const Color(0xFF0085F0), offset: const Offset(5, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header strip
          Container(
            color: scheme.onSurface,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                Text('PEERPREP · CLASS PASS',
                    style: AppTheme.label(context,
                        size: 9,
                        weight: FontWeight.w700,
                        color: scheme.surface)),
                const Spacer(),
                Text(printNo(seed),
                    style: AppTheme.label(context,
                        size: 9,
                        weight: FontWeight.w700,
                        color: const Color(0xFF5AC8FF))),
              ],
            ),
          ),
          // Class info
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(detail,
                    style: TextStyle(fontSize: 12.5, color: scheme.muted)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('PAID', style: AppTheme.label(context, size: 9)),
                    const SizedBox(width: 8),
                    Text('$cost CR',
                        style: AppTheme.data(context,
                            size: 16, weight: FontWeight.w700)),
                    const SizedBox(width: 6),
                    Icon(Icons.check_circle, size: 18, color: scheme.violet),
                  ],
                ),
              ],
            ),
          ),
          // Punched perforation
          SizedBox(
            height: 26,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: SizedBox(
                    height: 1.5,
                    child: CustomPaint(
                      size: const Size(double.infinity, 1.5),
                      painter: _DashPainter(scheme.onSurface),
                    ),
                  ),
                ),
                _notch(scheme, left: -9),
                _notch(scheme, right: -9),
              ],
            ),
          ),
          // Stub — the ticket UUID, bold, spanning the bottom.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 11, 16, 13),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(_uuid(seed).toUpperCase(),
                  style: AppTheme.data(context,
                      size: 13,
                      weight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: scheme.onSurface)),
            ),
          ),
        ],
      ),
    );
  }

  /// Punched half-circle notch on the ticket edge.
  Widget _notch(ColorScheme scheme, {double? left, double? right}) {
    return Positioned(
      left: left,
      right: right,
      top: 4,
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.surface,
          border: Border.all(color: scheme.onSurface, width: 1.5),
        ),
      ),
    );
  }
}

/// Horizontal dashed line.
class _DashPainter extends CustomPainter {
  _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, y), Offset(x + 4, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) => old.color != color;
}

/// A UUID-v4-ish string, seeded so it stays stable across rebuilds.
String _uuid(int seed) {
  final r = Random(seed);
  const hex = '0123456789abcdef';
  String block(int n) =>
      List.generate(n, (_) => hex[r.nextInt(16)]).join();
  return '${block(8)}-${block(4)}-4${block(3)}-${block(4)}-${block(12)}';
}

/// Icons.fingerprint with a retro scan line sweeping across it.
class _FingerprintScan extends StatefulWidget {
  const _FingerprintScan({this.size = 96});
  final double size;

  @override
  State<_FingerprintScan> createState() => _FingerprintScanState();
}

class _FingerprintScanState extends State<_FingerprintScan>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            // Ease the sweep down then hold briefly at the bottom.
            final t = Curves.easeInOut.transform((_c.value * 1.25).clamp(0.0, 1.0));
            return Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.fingerprint,
                    size: widget.size, color: scheme.onSurface),
                Positioned(
                  top: t * widget.size,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 2,
                    color: scheme.primary,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
