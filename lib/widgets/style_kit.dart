import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'motion.dart';
import 'print_mark.dart';

/// Editorial screen header — replaces AppBar on tab screens.
/// Small eyebrow label, big Fraunces title, optional trailing widget.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader(this.title,
      {super.key, this.eyebrow, this.trailing, this.titleStyle});

  final String title;
  final String? eyebrow;
  final Widget? trailing;
  final TextStyle? titleStyle; // override the default editorial title face

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = titleStyle ?? AppTheme.editorial(context, size: 36);
    // Nothing-OS signature: a trailing "." or "," is coloured.
    final dotted = title.endsWith('.') || title.endsWith(',');
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) ...[
                  Text(eyebrow!.toUpperCase(),
                      style: AppTheme.label(context,
                          size: 11.5, weight: FontWeight.w700)),
                  const SizedBox(height: 4),
                ],
                // Scale long titles down to keep them on one line.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: dotted
                      ? Text.rich(TextSpan(children: [
                          TextSpan(
                              text: title.substring(0, title.length - 1),
                              style: style),
                          TextSpan(
                              text: title.substring(title.length - 1),
                              style:
                                  style.copyWith(color: scheme.highlight)),
                        ]))
                      : Text(title, style: style),
                ),
              ],
            ),
          ),
          if (trailing != null) const SizedBox(width: 14),
          ?trailing,
        ],
      ),
    );
  }
}

/// Retro machine panel: sharp 1.5px frame + inverted mono title strip,
/// optional CRT scanlines and a hard offset shadow. The wallet's terminal
/// language, shared.
class RetroPanel extends StatelessWidget {
  const RetroPanel({
    super.key,
    required this.title,
    this.trailing,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.shadowColor,
    this.dotMatrix = false,
    this.filledHeader = true,
    this.trailingColor,
  });

  final String title;
  final String? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? shadowColor; // hard 5px offset block when set
  final bool dotMatrix; // dotted-matrix texture behind the content
  // false → header shares the body colour (a divider separates it)
  final bool filledHeader;
  final Color? trailingColor; // accent for the trailing label (default: fg)

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final headerBg = filledHeader ? scheme.onSurface : scheme.surface;
    final headerFg = filledHeader ? scheme.surface : scheme.onSurface;
    Widget body = Padding(padding: padding, child: child);
    if (dotMatrix) {
      body = Stack(children: [
        Positioned.fill(
          child: CustomPaint(
              painter:
                  DotGridPainter(scheme.onSurface.withValues(alpha: 0.12))),
        ),
        body,
      ]);
    }
    final panel = Container(
      decoration: BoxDecoration(
          color: scheme.surface,
          border: Border.all(color: scheme.onSurface, width: 1.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            // No divider — when unfilled the header blends into the body,
            // so the panel reads as one whole container.
            color: headerBg,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              children: [
                Text(title,
                    style: AppTheme.label(context,
                        size: 9.5, weight: FontWeight.w700, color: headerFg)),
                const Spacer(),
                if (trailing != null)
                  Text(trailing!,
                      style: AppTheme.label(context,
                          size: 9.5,
                          weight: FontWeight.w700,
                          color: trailingColor ?? headerFg)),
              ],
            ),
          ),
          body,
        ],
      ),
    );
    if (shadowColor == null) return panel;
    return Container(
      margin: const EdgeInsets.only(right: 5, bottom: 5),
      decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: shadowColor!, offset: const Offset(5, 5))]),
      child: panel,
    );
  }
}

/// Horizontal CRT scanlines, 3px apart.
class ScanlinePainter extends CustomPainter {
  ScanlinePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var y = 0.0; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant ScanlinePainter old) => old.color != color;
}

/// Dotted-matrix texture — a regular grid of small dots.
class DotGridPainter extends CustomPainter {
  DotGridPainter(this.color, {this.gap = 9, this.radius = 1});
  final Color color;
  final double gap;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = gap / 2; y < size.height; y += gap) {
      for (var x = gap / 2; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DotGridPainter old) =>
      old.color != color || old.gap != gap || old.radius != radius;
}

/// Retro dotted hairline — Nothing-OS take on the divider.
class DottedRule extends StatelessWidget {
  const DottedRule({super.key, this.color});
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 2,
      child: CustomPaint(
        size: const Size(double.infinity, 2),
        painter: _DotsPainter(
            color ?? Theme.of(context).colorScheme.border),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 1.0; x < size.width; x += 7) {
      canvas.drawCircle(Offset(x, size.height / 2), 1, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DotsPainter old) => old.color != color;
}

/// Section marker — a tiny fingerprint fragment (seeded by the label itself)
/// + label + hairline. Replaces plain uppercase section titles.
class SectionMark extends StatelessWidget {
  const SectionMark(this.label, {super.key, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = color ?? scheme.muted;
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Row(
        children: [
          PrintMark(
              seed: seedFrom(label),
              size: 18,
              innerRatio: 0.55,
              animate: false,
              color: c),
          const SizedBox(width: 9),
          Text(label.toUpperCase(),
              style: AppTheme.label(context,
                  color: c, weight: FontWeight.w700)),
          const SizedBox(width: 14),
          const Expanded(child: DottedRule()),
        ],
      ),
    );
  }
}

/// Day rail — a rotated mono label + hairline running down the left of a
/// group of rows. The calendar is the skeleton: content hangs off the rail.
class DayRail extends StatelessWidget {
  const DayRail({
    super.key,
    required this.label,
    required this.children,
    this.color,
  });

  final String label;
  final List<Widget> children;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = color ?? scheme.muted;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 20,
              child: Column(
                children: [
                  RotatedBox(
                    quarterTurns: -1,
                    child: Text(label.toUpperCase(),
                        style: AppTheme.label(context,
                            size: 10.5, color: c, weight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                      child: Center(
                          child: Container(width: 1, color: scheme.border))),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children)),
          ],
        ),
      ),
    );
  }
}

// The four style languages. One file — they're small and always used together.

/// Style 1 — Minimal card: soft rounded, 0.5px border, generous padding.
class MinimalCard extends StatelessWidget {
  const MinimalCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final card = Material(
      color: scheme.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.border, width: 0.5),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(padding: padding, child: child),
      ),
    );
    return onTap == null ? card : PressScale(child: card);
  }
}

/// Style 2 — Bold editorial: oversized Fraunces text, no card chrome.
class EditorialHeadline extends StatelessWidget {
  const EditorialHeadline(
    this.text, {
    super.key,
    this.size = 40,
    this.color,
  });

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTheme.editorial(context, size: size, color: color));
}

/// Urgent, act-now banner with a live pulse dot in rose.
/// Hairline border, no fill — loud color, quiet chrome.
class AlertBanner extends StatelessWidget {
  const AlertBanner({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.highlight),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          PulseDot(color: scheme.highlight),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message,
                style: const TextStyle(
                    fontSize: 13.5, fontWeight: FontWeight.w500)),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(foregroundColor: scheme.highlight),
              child: Text(actionLabel!,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}

/// Style 3 — Outlined: sharp corners, 1px full border, hairline dividers.
class OutlinedSection extends StatelessWidget {
  const OutlinedSection({super.key, required this.children, this.title});

  final List<Widget> children;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child:
                Text(title!.toUpperCase(), style: AppTheme.label(context)),
          ),
        DecoratedBox(
          decoration: BoxDecoration(border: Border.all(color: scheme.border)),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Style 3 — a dense list row for transactions, settings, attendees.
class OutlinedListRow extends StatelessWidget {
  const OutlinedListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.leading,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w500)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: TextStyle(fontSize: 12, color: scheme.muted)),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Retro confirm dialog — ink title strip, message, CANCEL / confirm buttons.
/// Returns true only when the user confirms.
Future<bool> showRetroConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  Color? accent,
}) async {
  final scheme = Theme.of(context).colorScheme;
  final acc = accent ?? scheme.primary;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: scheme.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: scheme.onSurface, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: scheme.onSurface,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(title.toUpperCase(),
                style: AppTheme.label(context,
                    size: 10, weight: FontWeight.w700, color: scheme.surface)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            child: Text(message,
                style: TextStyle(
                    fontSize: 14, height: 1.5, color: scheme.onSurface)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: _DialogBtn(
                    label: 'CANCEL',
                    filled: false,
                    onTap: () => Navigator.of(ctx).pop(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DialogBtn(
                    label: confirmLabel.toUpperCase(),
                    filled: true,
                    accent: acc,
                    onTap: () => Navigator.of(ctx).pop(true),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  return ok ?? false;
}

class _DialogBtn extends StatelessWidget {
  const _DialogBtn(
      {required this.label,
      required this.onTap,
      this.filled = false,
      this.accent});
  final String label;
  final VoidCallback onTap;
  final bool filled;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final inner = Container(
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? scheme.onSurface : Colors.transparent,
        border: Border.all(color: scheme.onSurface, width: 1.5),
      ),
      child: Text(label,
          style: AppTheme.data(context,
              size: 12.5,
              weight: FontWeight.w700,
              letterSpacing: 1,
              color: filled ? scheme.surface : scheme.onSurface)),
    );
    return GestureDetector(
      onTap: onTap,
      child: filled && accent != null
          ? Container(
              margin: const EdgeInsets.only(right: 3, bottom: 3),
              decoration: BoxDecoration(boxShadow: [
                BoxShadow(color: accent!, offset: const Offset(3, 3))
              ]),
              child: inner,
            )
          : inner,
    );
  }
}

/// Full-width hard-edged retro button — filled ink or outlined, optional
/// coloured offset shadow.
class RetroButton extends StatelessWidget {
  const RetroButton(
    this.label, {
    super.key,
    required this.onTap,
    this.filled = true,
    this.shadowColor,
    this.height = 52,
    this.fillColor,
    this.textColor,
    this.bordered = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;
  final Color? shadowColor;
  final double height;
  final Color? fillColor; // custom fill (defaults to ink when filled)
  final Color? textColor;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = filled ? (fillColor ?? scheme.onSurface) : Colors.transparent;
    final fg = textColor ?? (filled ? scheme.surface : scheme.onSurface);
    final inner = Container(
      height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: bg,
        border: bordered
            ? Border.all(color: scheme.onSurface, width: 1.5)
            : null,
      ),
      child: Text(label.toUpperCase(),
          style: AppTheme.data(context,
              size: 13.5,
              weight: FontWeight.w700,
              letterSpacing: 1.2,
              color: fg)),
    );
    return PressScale(
      onTap: onTap,
      child: shadowColor == null
          ? inner
          : Container(
              margin: const EdgeInsets.only(right: 4, bottom: 4),
              decoration: BoxDecoration(boxShadow: [
                BoxShadow(color: shadowColor!, offset: const Offset(4, 4))
              ]),
              child: inner,
            ),
    );
  }
}

/// Shared retro ID card — always dark (black card, white text), dot-matrix,
/// blue offset shadow, tappable QR. Used by student home & tutor studio.
class RetroIdCard extends StatelessWidget {
  const RetroIdCard({
    super.key,
    required this.idLabel,
    required this.name,
    required this.role,
    required this.detail,
  });

  final String idLabel; // e.g. 'PEERPREP STUDENT ID'
  final String name;
  final String role; // 'STUDENT · ISSUED THIS TERM'
  final String detail; // 'CLASS 12 · CBSE'

  @override
  Widget build(BuildContext context) {
    final seed = seedFrom(name);
    return Theme(
      data: AppTheme.dark, // black card in both light & dark app themes
      child: Builder(builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return RetroPanel(
          title: idLabel,
          trailing: printNo(seed),
          trailingColor: const Color(0xFF5AC8FF),
          shadowColor: const Color(0xFF0085F0),
          dotMatrix: true,
          filledHeader: false,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface)),
                    const SizedBox(height: 4),
                    Text(role,
                        style: AppTheme.label(context,
                            size: 9.5, color: scheme.muted)),
                    const SizedBox(height: 10),
                    Text(detail,
                        style: AppTheme.data(context,
                            size: 12, weight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => showPrintQr(context, idLabel, name, seed),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.qr_code_2, size: 74, color: scheme.onSurface),
                    const SizedBox(height: 4),
                    Text('TAP TO SCAN',
                        style: AppTheme.label(context,
                            size: 7.5, color: scheme.muted)),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

/// Scannable QR dialog for an ID card (placeholder QR from qrserver).
void showPrintQr(BuildContext context, String idLabel, String name, int seed) {
  final url = 'https://api.qrserver.com/v1/create-qr-code/?size=240x240&margin=0'
      '&data=${Uri.encodeComponent('PEERPREP ID ${printNo(seed)} · $name')}';
  showDialog<void>(
    context: context,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      return Dialog(
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: scheme.onSurface, width: 1.5),
          borderRadius: BorderRadius.zero,
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('SCAN ${idLabel.replaceAll('PEERPREP ', '')}',
                  style: AppTheme.label(context,
                      size: 11, weight: FontWeight.w700)),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.white,
                child: Image.network(
                  url,
                  width: 200,
                  height: 200,
                  fit: BoxFit.contain,
                  loadingBuilder: (_, child, progress) => progress == null
                      ? child
                      : const SizedBox(
                          width: 200,
                          height: 200,
                          child: Center(child: CircularProgressIndicator())),
                  errorBuilder: (_, _, _) => const SizedBox(
                      width: 200,
                      height: 200,
                      child: Icon(Icons.qr_code_2, size: 120)),
                ),
              ),
              const SizedBox(height: 14),
              Text('PRINT ${printNo(seed)}',
                  style: AppTheme.label(context, size: 10)),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
