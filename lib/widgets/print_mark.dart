import 'dart:math';

import 'package:flutter/material.dart';

/// The PeerPrep signature: a generative fingerprint of concentric ridge
/// arcs, deterministically seeded — every person gets their own print.
/// "Learning has a fingerprint."

int seedFrom(String s) =>
    s.codeUnits.fold(17, (a, b) => a * 31 + b) & 0x7fffffff;

/// Registry number stamped on specimen frames — stable per seed.
String printNo(int seed) => '№ ${10000 + seed % 90000}';

/// Specimen frame — four corner registration ticks, like a scanned print
/// card in a records office. Reserved for identity moments: the home print
/// card, onboarding, booking confirmations.
class SpecimenFrame extends StatelessWidget {
  const SpecimenFrame({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      foregroundPainter:
          _TickPainter(color ?? scheme.onSurface.withValues(alpha: 0.45)),
      child: Padding(padding: padding, child: child),
    );
  }
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.color);

  final Color color;
  static const _short = 4.0; // outward stub
  static const _long = 20.0; // inward arm (toward the icon)
  static const _inset = 16.0; // distance from the corner

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.square;
    // Asymmetric crosshairs at top-left and bottom-right: a short stub
    // outward, a long arm reaching inward toward the icon.
    final marks = [
      (const Offset(_inset + 8, _inset + 8), 1.0), // top-left pulled inward
      (Offset(size.width - _inset, size.height - _inset), -1.0),
    ];
    for (final (p, s) in marks) {
      canvas.drawLine(
          p + Offset(-s * _short, 0), p + Offset(s * _long, 0), paint);
      canvas.drawLine(
          p + Offset(0, -s * _short), p + Offset(0, s * _long), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TickPainter old) => old.color != color;
}

class PrintMark extends StatelessWidget {
  const PrintMark({
    super.key,
    required this.seed,
    required this.size,
    this.color,
    this.animate = true,
    this.innerRatio = 0.22,
  });

  final int seed;
  final double size;
  final Color? color;
  final bool animate;
  final double innerRatio; // where ridges start, as fraction of radius

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    if (!animate) {
      return CustomPaint(
          size: Size.square(size),
          painter: _PrintPainter(seed: seed, color: c, innerRatio: innerRatio));
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeOutCubic,
      builder: (_, t, _) => CustomPaint(
        size: Size.square(size),
        painter: _PrintPainter(
            seed: seed, color: c, progress: t, innerRatio: innerRatio),
      ),
    );
  }
}

/// An avatar sitting inside its person's own ridge ring.
class PrintRingAvatar extends StatelessWidget {
  const PrintRingAvatar({
    super.key,
    required this.image,
    required this.seed,
    this.radius = 20,
    this.color,
  });

  final ImageProvider image;
  final int seed;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final outer = radius + 7;
    return SizedBox(
      width: outer * 2,
      height: outer * 2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PrintMark(
            seed: seed,
            size: outer * 2,
            color: color ?? scheme.primary,
            animate: false,
            innerRatio: 0.82, // tight ring hugging the avatar
          ),
          CircleAvatar(
              radius: radius,
              backgroundColor: scheme.outline.withValues(alpha: 0.45),
              backgroundImage: image),
        ],
      ),
    );
  }
}

class _PrintPainter extends CustomPainter {
  _PrintPainter({
    required this.seed,
    required this.color,
    this.progress = 1,
    this.innerRatio = 0.22,
  });

  final int seed;
  final Color color;
  final double progress;
  final double innerRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(seed);
    final center = size.center(Offset.zero);
    final maxR = size.shortestSide / 2 - 2;
    final tight = innerRatio > 0.5;

    if (tight) {
      _paintRings(canvas, center, maxR, rnd, 3);
    } else {
      // Realistic fingerprint silhouette: oval (taller than wide) packed
      // with concentric ridges and a small whorl core.
      final w = maxR * 0.78;
      final h = maxR * 0.96;
      // Clip the ridges to the oval so we get a fingerprint shape, not a
      // target.
      canvas.save();
      canvas.clipPath(_ovalPath(center, w, h));
      _paintRings(canvas, center, h, rnd, 12);
      canvas.restore();
      // Oval outline so the print reads as a fingerprint silhouette.
      canvas.drawOval(
        Rect.fromCenter(center: center, width: w * 2, height: h * 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = color.withValues(alpha: 0.55),
      );
    }
  }

  /// Concentric ridges, each split into 1–3 arc segments — denser and
  /// closer to the edge than the old target-style rings.
  void _paintRings(
      Canvas canvas, Offset center, double maxR, Random rnd, int rings) {
    for (var i = 0; i < rings; i++) {
      final t = rings == 1 ? 1.0 : i / (rings - 1);
      final r = (maxR * 0.18) + (maxR * 0.82) * t;
      final width = 1.0 + rnd.nextDouble() * 0.7;
      final alpha = 0.45 + rnd.nextDouble() * 0.45;
      final segments = 1 + rnd.nextInt(3);
      final segs = [
        for (var s = 0; s < segments; s++)
          (
            start: rnd.nextDouble() * 2 * pi,
            sweep: 0.6 + rnd.nextDouble() * 2.0,
          ),
      ];
      final ringT = (progress * rings - i).clamp(0.0, 1.0);
      if (ringT == 0) continue;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: alpha);
      for (final seg in segs) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: r),
          seg.start,
          seg.sweep * ringT,
          false,
          paint,
        );
      }
    }
  }

  Path _ovalPath(Offset center, double w, double h) {
    return Path()
      ..addOval(Rect.fromCenter(
          center: center, width: w * 2, height: h * 2));
  }

  @override
  bool shouldRepaint(covariant _PrintPainter old) =>
      old.progress != progress || old.seed != seed || old.color != color;
}
