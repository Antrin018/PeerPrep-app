import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../theme/app_theme.dart';

/// Floating notched bottom nav. The SELECTED tab pops out of the bar as a
/// raised rounded-rect block (high-contrast fill) nesting in a curved notch
/// cut from the bar; the tab's name sits in the bar beneath it. On every
/// selection the block + notch *travel* to the new tab. Monochrome.
///
/// Motion:
///  · select → notch + raised block slide to the tab (easeInOutCubic),
///    icons/labels crossfade continuously during the travel
///  · tab change → body crossfades + slides up a touch
///  · scroll  → bar hides on scroll-down, returns on scroll-up
class NavShell extends StatefulWidget {
  const NavShell({
    super.key,
    required this.body,
    required this.items,
    required this.index,
    required this.onTap,
  });

  final Widget body;
  final List<({IconData icon, IconData active, String label})> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  State<NavShell> createState() => _NavShellState();
}

class _NavShellState extends State<NavShell> {
  bool _visible = true;

  bool _onScroll(UserScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    if (n.direction == ScrollDirection.reverse && _visible) {
      setState(() => _visible = false);
    } else if (n.direction == ScrollDirection.forward && !_visible) {
      setState(() => _visible = true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NotificationListener<UserScrollNotification>(
        onNotification: _onScroll,
        child: _TabTransition(index: widget.index, child: widget.body),
      ),
      extendBody: true, // content runs under the bar — the glass blurs it
      bottomNavigationBar: IgnorePointer(
        ignoring: !_visible,
        child: AnimatedSlide(
          offset: _visible ? Offset.zero : const Offset(0, 1.4),
          duration: const Duration(milliseconds: 220),
          curve: _visible ? Curves.easeIn : Curves.easeOut,
          child: AnimatedOpacity(
            opacity: _visible ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: _NotchBar(
              items: widget.items,
              index: widget.index,
              onTap: widget.onTap,
            ),
          ),
        ),
      ),
    );
  }
}

/// Geometry constants — one place to tune the bar's size.
/// The block dips only (blockSize - headroom) = 8lp into the bar, so it
/// hovers clearly above it with an air gap ringed by the notch curve.
const _barHeight = 58.0;
const _headroom = 40.0; // transparent space above the bar the block rises into
const _blockSize = 44.0;
const _notchHalfWidth = 40.0;
const _notchDepth = 20.0;

class _NotchBar extends StatelessWidget {
  const _NotchBar({
    required this.items,
    required this.index,
    required this.onTap,
  });

  final List<({IconData icon, IconData active, String label})> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: SizedBox(
        height: _barHeight + _headroom,
        // One animated value drives everything: the selected cell position.
        // Notch, raised block and per-cell fades all ride the same tween,
        // so they travel together.
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: index.toDouble()),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
          builder: (context, pos, _) => LayoutBuilder(
            builder: (context, c) {
              final cellW = c.maxWidth / items.length;
              final cx = pos * cellW + cellW / 2;
              final isDark = scheme.brightness == Brightness.dark;

              Widget bar = CustomPaint(
                painter: _NotchedBarPainter(
                  cx: cx,
                  // Dark: black frosted glass with a hairline white-5
                  // border. Light: opaque card with a soft shadow.
                  color: isDark ? const Color(0xD9050508) : scheme.card,
                  borderColor: Colors.transparent, // no border either mode
                  shadow: !isDark,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: _NavCell(
                          item: items[i],
                          // 0 = this cell is selected, 1 = far away.
                          distance: (pos - i).abs().clamp(0.0, 1.0),
                          onTap: () => onTap(i),
                        ),
                      ),
                  ],
                ),
              );
              if (isDark) {
                // Frost: blur whatever scrolls beneath, clipped to the
                // notched silhouette so the notch stays crisp.
                bar = ClipPath(
                  clipper: _NotchClipper(cx),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: bar,
                  ),
                );
              }

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // The bar with the traveling notch cut out of it.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: _barHeight,
                    child: bar,
                  ),
                  // The raised block carrying the active icon.
                  Positioned(
                    left: cx - _blockSize / 2,
                    top: 0,
                    width: _blockSize,
                    height: _blockSize,
                    child: Material(
                      color: scheme.onSurface, // pops in the opposite color
                      elevation: 6,
                      borderRadius: BorderRadius.circular(15),
                      child: InkWell(
                        onTap: () => onTap(index),
                        borderRadius: BorderRadius.circular(15),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: Icon(
                            items[index].active,
                            key: ValueKey(index),
                            size: 24,
                            color: scheme.surface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A single slot in the bar. Its icon fades OUT as the block arrives above
/// it, and its label fades IN beneath the notch — continuously during the
/// travel, driven by [distance].
class _NavCell extends StatelessWidget {
  const _NavCell({
    required this.item,
    required this.distance,
    required this.onTap,
  });

  final ({IconData icon, IconData active, String label}) item;
  final double distance; // 0 = selected … 1 = not selected
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: distance,
            child: Icon(item.icon, size: 22, color: scheme.muted),
          ),
          // Sits in the strip of bar left below the notch (notch reaches
          // _notchRadius deep; the label hugs the bar's bottom edge).
          Positioned(
            bottom: 1,
            child: Opacity(
              opacity: 1 - distance,
              child: Text(
                item.label,
                style: AppTheme.label(context,
                    size: 10.5,
                    color: scheme.onSurface,
                    weight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The bar silhouette: rounded rect minus a smooth parabola-like scoop at
/// [cx] — flat entry tangents easing into a shallow dip, no sharp corners.
Path _barPath(Size size, double cx) {
  final bar = Path()
    ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size, const Radius.circular(26)));
  const w = _notchHalfWidth, d = _notchDepth;
  final bite = Path()
    ..moveTo(cx - w, 0)
    ..cubicTo(cx - w * 0.45, 0, cx - w * 0.45, d, cx, d)
    ..cubicTo(cx + w * 0.45, d, cx + w * 0.45, 0, cx + w, 0)
    ..close();
  return Path.combine(PathOperation.difference, bar, bite);
}

class _NotchClipper extends CustomClipper<Path> {
  _NotchClipper(this.cx);
  final double cx;

  @override
  Path getClip(Size size) => _barPath(size, cx);

  @override
  bool shouldReclip(covariant _NotchClipper old) => old.cx != cx;
}

/// Fills + outlines the notched silhouette; the hairline stroke keeps the
/// notch curve legible. [shadow] off for the frosted-glass variant.
class _NotchedBarPainter extends CustomPainter {
  _NotchedBarPainter({
    required this.cx,
    required this.color,
    required this.borderColor,
    required this.shadow,
  });

  final double cx;
  final Color color;
  final Color borderColor;
  final bool shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _barPath(size, cx);
    if (shadow) {
      canvas.drawShadow(
          path.shift(const Offset(0, 4)),
          Colors.black.withValues(alpha: 0.45),
          10,
          true);
    }
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = borderColor);
  }

  @override
  bool shouldRepaint(covariant _NotchedBarPainter old) =>
      old.cx != cx ||
      old.color != color ||
      old.borderColor != borderColor ||
      old.shadow != shadow;
}

/// Replays a short fade + upward slide on the body whenever the tab index
/// changes — the IndexedStack keeps each tab's state, this just animates
/// the swap so nav and content feel connected.
class _TabTransition extends StatefulWidget {
  const _TabTransition({required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  State<_TabTransition> createState() => _TabTransitionState();
}

class _TabTransitionState extends State<_TabTransition>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 220), value: 1);

  @override
  void didUpdateWidget(covariant _TabTransition old) {
    super.didUpdateWidget(old);
    if (widget.index != old.index) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    return AnimatedBuilder(
      animation: curve,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: 0.4 + 0.6 * curve.value,
        child: Transform.translate(
          offset: Offset(0, (1 - curve.value) * 10),
          child: child,
        ),
      ),
    );
  }
}
