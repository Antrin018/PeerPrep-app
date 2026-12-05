import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/mock/mock_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/motion.dart';
import '../../widgets/style_kit.dart';

/// Wallet — retro machine on a credit card. The balance lives on a
/// blue→violet card (dot-matrix figure, chip, contactless mark); amount
/// entry is a terminal prompt, packs are chunky keys, CTA is a hard-shadow
/// block. Sharp corners, on-palette (electric blue + violet).
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key, this.openToken = 0});

  /// Bumped by the shell each time the wallet tab is opened, to re-run the
  /// fingerprint's one-shot shake hint.
  final int openToken;

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final _amount = TextEditingController(text: '1000');
  bool _revealed = false; // card number: masked ↔ full digits

  static const _tiers = [
    (credits: 500, price: 500, tag: null),
    (credits: 1000, price: 950, tag: 'POPULAR'),
    (credits: 2500, price: 2250, tag: 'BEST'),
  ];

  int get _credits => int.tryParse(_amount.text) ?? 0;

  /// Tier discounts apply when the entered amount matches a pack;
  /// any other amount is 1 credit = 1 rupee.
  int get _price {
    for (final t in _tiers) {
      if (t.credits == _credits) return t.price;
    }
    return _credits;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Entrance(child: _creditCard(scheme)),
            const SizedBox(height: 24),
            Entrance(
              index: 1,
              child: Text(
                'ENTER AMOUNT',
                style: AppTheme.label(
                  context,
                  size: 10.5,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Entrance(index: 2, child: _promptField(scheme)),
            const SizedBox(height: 14),
            Entrance(
              index: 3,
              child: Row(
                children: [
                  for (final (i, t) in _tiers.indexed) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(child: _packKey(t, scheme)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
            Entrance(index: 4, child: _buyButton(scheme)),

            // ── History — a light retro touch: framed panel + title strip.
            const SizedBox(height: 26),
            Entrance(index: 5, child: _historyPanel(scheme)),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  /// The balance as a retro card: flat violet, 2px frame, hard electric-blue
  /// offset shadow, CRT scanlines, dot-matrix figures. No gradients.
  /// Slightly rounded outer corners — still on-palette with the retro
  /// machine language.
  Widget _creditCard(ColorScheme scheme) {
    // Light mode: black ink. Dark mode: keep the light-on-color print.
    final ink = scheme.brightness == Brightness.light
        ? scheme.onSurface
        : scheme.onPrimary;
    return Container(
      // Hard black offset shadow behind the card.
      margin: const EdgeInsets.only(right: 6, bottom: 6),
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(color: scheme.onSurface, offset: const Offset(6, 6)),
        ],
        borderRadius: BorderRadius.circular(2),
      ),
      child: AspectRatio(
        aspectRatio: 1.62,
        child: Container(
          decoration: BoxDecoration(
            // very light blue — almost white with a noticeable tint.
            color: const Color(0xFFDDEBFF),
            border: Border.all(color: scheme.onSurface, width: 2),
            borderRadius: BorderRadius.circular(2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Stack(
              children: [
                // CRT scanlines across the whole card.
                Positioned.fill(
                  child: CustomPaint(
                    painter: ScanlinePainter(ink.withValues(alpha: 0.07)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'PEERPREP',
                            style: AppTheme.label(
                              context,
                              size: 12,
                              weight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 6,
                            height: 6,
                            color: const Color(0xFF5AC8FF),
                          ),
                          const Spacer(),
                          // Boxed retro tag.
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: ink, width: 1.5),
                            ),
                            child: Text(
                              'CR CARD',
                              style: AppTheme.label(
                                context,
                                size: 8.5,
                                weight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _chip(ink),
                      const Spacer(),
                      Text(
                        '${comma(creditBalance)} CR',
                        style: AppTheme.data(
                          context,
                          size: 36,
                          weight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Masked card number — tap (or the pulsing fingerprint)
                      // to reveal the full mono digits.
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _revealed = !_revealed),
                        child: Row(
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              transitionBuilder: (child, anim) =>
                                  FadeTransition(opacity: anim, child: child),
                              child: Text(
                                _revealed
                                    ? '5312  8842  1907'
                                    : '5312  ••••  ••••',
                                key: ValueKey(_revealed),
                                style: AppTheme.data(
                                  context,
                                  size: 13,
                                  weight: FontWeight.w600,
                                  letterSpacing: 1.5,
                                  color: ink.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Shake(
                              trigger: widget.openToken,
                              child: Icon(Icons.fingerprint,
                                  size: 30, color: ink),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            'AARAV MALHOTRA',
                            style: AppTheme.label(
                              context,
                              size: 10,
                              weight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 5,
                                height: 5,
                                color: const Color(0xFF5AC8FF),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '1 CR = 1 INR',
                                style: AppTheme.data(
                                  context,
                                  size: 9.5,
                                  weight: FontWeight.w600,
                                  color: ink.withValues(alpha: 0.75),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// History as a retro ledger panel; the first 5 entries show directly,
  /// the rest scroll inside the panel.
  Widget _historyPanel(ColorScheme scheme) {
    const visible = 5;
    final rowH = 64.0; // tight fit per row (title + subtitle + padding)
    final panelH = visible * rowH + 4;
    final list = Column(
      children: [
        for (final (i, t) in transactions.indexed) ...[
          if (i > 0) const Divider(height: 1),
          OutlinedListRow(
            title: t.title,
            subtitle: t.subtitle,
            trailing: Text(
              t.amount > 0 ? '+${comma(t.amount)}' : comma(t.amount),
              style: AppTheme.data(
                context,
                size: 13.5,
                weight: FontWeight.w700,
                color: t.amount > 0 ? scheme.primary : scheme.onSurface,
              ),
            ),
          ),
        ],
      ],
    );
    final body = transactions.length <= visible
        ? list
        : SizedBox(
            height: panelH,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: list,
            ),
          );
    return RetroPanel(
      title: 'TRANSACTION LOG',
      trailing: '${transactions.length} ENTRIES',
      child: body,
    );
  }

  /// EMV chip — square, 2px frame with contact lines. Retro, no rounding.
  Widget _chip(Color ink) {
    return Container(
      width: 40,
      height: 30,
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.15),
        border: Border.all(color: ink, width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var i = 0; i < 3; i++)
            Container(height: 1.2, color: ink.withValues(alpha: 0.6)),
        ],
      ),
    );
  }

  /// Terminal prompt: "> 1000" — square 2px frame, no fill.
  Widget _promptField(ColorScheme scheme) {
    final frame = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: scheme.onSurface, width: 2),
    );
    return TextField(
      controller: _amount,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      onChanged: (_) => setState(() {}),
      style: AppTheme.data(context, size: 22, weight: FontWeight.w700),
      decoration: InputDecoration(
        filled: false,
        prefixText: '> ',
        prefixStyle: AppTheme.data(
          context,
          size: 22,
          weight: FontWeight.w700,
          color: scheme.primary,
        ),
        hintText: '0',
        suffixText: 'CR',
        suffixStyle: AppTheme.label(context, size: 12, weight: FontWeight.w700),
        enabledBorder: frame,
        focusedBorder: frame.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
    );
  }

  /// Square machine key. Selected key inverts like a pressed toggle.
  Widget _packKey(
    ({int credits, int price, String? tag}) t,
    ColorScheme scheme,
  ) {
    final selected = _credits == t.credits;
    final fg = selected ? scheme.surface : scheme.onSurface;
    return GestureDetector(
      onTap: () => setState(() => _amount.text = '${t.credits}'),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? scheme.onSurface : Colors.transparent,
          border: Border.all(color: scheme.onSurface, width: 2),
        ),
        child: Column(
          children: [
            Text(
              comma(t.credits),
              style: AppTheme.data(
                context,
                size: 19,
                weight: FontWeight.w700,
                color: fg,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              t.tag == null
                  ? '₹${comma(t.price)}'
                  : '₹${comma(t.price)} · ${t.tag}',
              style: AppTheme.data(
                context,
                size: 9.5,
                weight: FontWeight.w600,
                color: !selected
                    ? scheme.violet
                    : fg.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Chunky block CTA with a hard offset shadow — no pill, no gradient.
  Widget _buyButton(ColorScheme scheme) {
    final enabled = _credits > 0;
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: GestureDetector(
        onTap: enabled
            ? () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Mock checkout — ${comma(_credits)} credits for ₹${comma(_price)}',
                  ),
                ),
              )
            : null,
        child: Container(
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.onSurface,
            boxShadow: [
              BoxShadow(color: const Color(0xFF0085F0), offset: const Offset(4, 4)),
            ],
          ),
          child: Text(
            enabled
                ? 'BUY ${comma(_credits)} CR — ₹${comma(_price)}'
                : 'ENTER AN AMOUNT',
            style: AppTheme.data(
              context,
              size: 14,
              weight: FontWeight.w700,
              letterSpacing: 1.2,
              color: scheme.surface,
            ),
          ),
        ),
      ),
    );
  }
}
