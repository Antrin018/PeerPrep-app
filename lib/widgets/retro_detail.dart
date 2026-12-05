import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'style_kit.dart';

/// Shared retro detail layout (class & tutor pages): back header + file no,
/// inverted subject tag + editorial title closed by a dotted rule, a byline
/// slot, a panel with description + bento spec grid, optional extra content,
/// and a bottom bar with the price apart from a hard-edged CTA.
class RetroDetailPage extends StatelessWidget {
  const RetroDetailPage({
    super.key,
    required this.fileLabel,
    required this.accent,
    required this.title,
    required this.byline,
    required this.panelTitle,
    required this.description,
    required this.specs,
    required this.priceValue,
    required this.ctaLabel,
    required this.onCta,
    this.tag,
    this.leftTag,
    this.titleAside,
    this.rightTag,
    this.priceLabel = 'Price',
    this.extra = const [],
    this.panelExtra,
  });

  final String fileLabel, title, panelTitle, description;
  final String? tag; // default left ink tag (ignored when [leftTag] is set)
  final Color accent;
  final Widget byline;
  final Widget? leftTag; // custom left tag widget
  final Widget? titleAside; // widget left of the title (e.g. avatar)
  final Widget? rightTag;
  // `full` cells span the whole row; the rest pair up two-per-row.
  final List<({String label, String value, Color? color, bool full})> specs;
  final String priceLabel, priceValue, ctaLabel;
  final VoidCallback onCta;
  final List<Widget> extra;
  final Widget? panelExtra; // extra content inside the panel, below the grid

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header — back + file no.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 20, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.arrow_back, size: 20),
                        const SizedBox(width: 6),
                        Text('BACK',
                            style: AppTheme.label(context,
                                size: 10.5,
                                weight: FontWeight.w700,
                                color: scheme.onSurface)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(fileLabel,
                      style: AppTheme.label(context, size: 9.5)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Row(
                    children: [
                      leftTag ??
                          (tag != null
                              ? _inkTag(context, tag!)
                              : const SizedBox.shrink()),
                      const Spacer(),
                      ?rightTag,
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (titleAside != null) ...[
                        titleAside!,
                        const SizedBox(width: 14),
                      ],
                      Expanded(child: EditorialHeadline(title, size: 28)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DottedRule(color: scheme.onSurface),
                  const SizedBox(height: 20),
                  byline,
                  const SizedBox(height: 24),
                  RetroPanel(
                    title: panelTitle,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
                          child: Text(description,
                              style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.55,
                                  color: scheme.muted)),
                        ),
                        _bento(context, scheme),
                        if (panelExtra != null) ...[
                          Container(height: 1.5, color: scheme.onSurface),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: panelExtra!,
                          ),
                        ],
                      ],
                    ),
                  ),
                  ...extra,
                ],
              ),
            ),
            // Bottom bar — price apart from the CTA.
            Container(
              decoration: BoxDecoration(
                  border: Border(
                      top: BorderSide(color: scheme.onSurface, width: 1.5))),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(priceLabel.toUpperCase(),
                          style: AppTheme.label(context, size: 9)),
                      Text(priceValue,
                          style: AppTheme.data(context,
                              size: 22, weight: FontWeight.w700)),
                    ],
                  ),
                  const Spacer(),
                  _BlockButton(
                      label: ctaLabel, accent: accent, onTap: onCta),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bento(BuildContext context, ColorScheme scheme) {
    final children = <Widget>[];
    var i = 0;
    while (i < specs.length) {
      // Explicit full-width separator before every row — always complete.
      children.add(Container(height: 1.5, color: scheme.onSurface));
      final s = specs[i];
      if (s.full || i + 1 >= specs.length || specs[i + 1].full) {
        children.add(_cell(context, s));
        i += 1;
      } else {
        children.add(IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _cell(context, s)),
              Container(width: 1.5, color: scheme.onSurface),
              Expanded(child: _cell(context, specs[i + 1])),
            ],
          ),
        ));
        i += 2;
      }
    }
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }

  Widget _cell(BuildContext context,
      ({String label, String value, Color? color, bool full}) s) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.label, style: AppTheme.label(context, size: 8)),
          const SizedBox(height: 4),
          Text(s.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.data(context,
                  size: 14, weight: FontWeight.w700, color: s.color)),
        ],
      ),
    );
  }

  Widget _inkTag(BuildContext context, String text) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      color: scheme.onSurface,
      child: Text(text,
          style: AppTheme.label(context,
              size: 9.5, weight: FontWeight.w700, color: scheme.surface)),
    );
  }
}

/// Filled colour tag (live status, rating…).
class RetroFillTag extends StatelessWidget {
  const RetroFillTag(this.text, {super.key, required this.fill});
  final String text;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      color: fill,
      child: Text(text,
          style: AppTheme.label(context,
              size: 9.5, weight: FontWeight.w700, color: Colors.white)),
    );
  }
}

/// Hard-edged CTA with an accent offset shadow.
class _BlockButton extends StatelessWidget {
  const _BlockButton(
      {required this.label, required this.onTap, required this.accent});
  final String label;
  final VoidCallback onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 4, bottom: 4),
        decoration: BoxDecoration(
            boxShadow: [BoxShadow(color: accent, offset: const Offset(4, 4))]),
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 26),
          alignment: Alignment.center,
          color: scheme.onSurface,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label.toUpperCase(),
                  style: AppTheme.data(context,
                      size: 14,
                      weight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: scheme.surface)),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward, size: 17, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
