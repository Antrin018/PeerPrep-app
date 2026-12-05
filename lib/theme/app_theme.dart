import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Quasar palette — dark-first. Nothing outside this file defines a color.
/// Roles: electric blue = identity (prices, key numbers, nav) · violet /
/// purple = subject tints, data accents, the one CTA, and live/urgent moments.
/// No orange, no green.
abstract final class AppTheme {
  // Accent palette locked to two hues: electric blue + purple. Everything
  // that used to be rose / orange / red now maps onto the purple family.
  // Dark (primary theme)
  static const _blueD = Color(0xFF1FA9FF);
  static const _violetD = Color(0xFF8A5BFF);
  static const _purpleD = Color(0xFFD27BFF);
  static const _textD = Color(0xFFF5F5F7);
  static const _mutedD = Color(0xFF6B6B78);
  static const _bgD = Color(0xFF000000);
  static const _cardD = Color(0xFF0D0D13);
  static const _borderD = Color(0xFF26262F);

  // Light (derived companion)
  static const _blueL = Color(0xFF0085F0);
  static const _violetL = Color(0xFF8A6BFF);
  static const _purpleL = Color(0xFF8B2BE0);
  static const _textL = Color(0xFF050507);
  static const _mutedL = Color(0xFF6B6B78);
  static const _bgL = Color(0xFFF5F5F7);
  static const _cardL = Color(0xFFFFFFFF);
  static const _borderL = Color(0xFFE3E3EA);

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        primary: _blueD,
        violet: _violetD,
        highlight: _violetD, // was rose
        error: _violetD, // was red
        text: _textD,
        surface: _bgD,
        card: _cardD,
        border: _borderD,
        onFill: _bgD, // dark text "printed onto" color blocks
      );

  static ThemeData get light => _build(
        brightness: Brightness.light,
        primary: _blueL,
        violet: _violetL,
        highlight: _violetL, // was rose
        error: _violetL, // was red
        text: _textL,
        surface: _bgL,
        card: _cardL,
        border: _borderL,
        onFill: const Color(0xFFFFFFFF),
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color primary,
    required Color violet,
    required Color highlight,
    required Color error,
    required Color text,
    required Color surface,
    required Color card,
    required Color border,
    required Color onFill,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onFill,
      secondary: violet,
      onSecondary: onFill,
      tertiary: highlight, // scheme.tertiary == the one rose CTA
      onTertiary: onFill,
      error: error,
      onError: onFill,
      surface: surface,
      onSurface: text,
      surfaceContainerHighest: card, // scheme.card via extension
      outline: border,
      outlineVariant: border,
    );

    final textTheme = GoogleFonts.archivoTextTheme(
      brightness == Brightness.light
          ? ThemeData.light().textTheme
          : ThemeData.dark().textTheme,
    ).apply(bodyColor: text, displayColor: text);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: surface,
      textTheme: textTheme,
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.archivo(
            fontSize: 18, fontWeight: FontWeight.w600, color: text),
      ),
      // The ONE rose action per screen — pill-shaped, dark text on color.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: highlight,
          foregroundColor: onFill,
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
          textStyle:
              GoogleFonts.archivo(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          side: BorderSide(color: border),
          minimumSize: const Size.fromHeight(48),
          shape: const StadiumBorder(),
          textStyle:
              GoogleFonts.archivo(fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: GoogleFonts.archivo(
            color: brightness == Brightness.dark ? _mutedD : _mutedL),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withValues(alpha: 0.16),
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          GoogleFonts.archivo(fontSize: 12, fontWeight: FontWeight.w500),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? primary
                : (brightness == Brightness.dark ? _mutedD : _mutedL),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: primary.withValues(alpha: 0.18),
        checkmarkColor: primary,
        side: BorderSide(color: border),
        labelStyle: GoogleFonts.archivo(fontSize: 13, color: text),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  /// The motto voice — Fraunces italic, quiet. "Learning has a fingerprint."
  static TextStyle motto(BuildContext context, {double size = 14}) =>
      GoogleFonts.fraunces(
          fontSize: size,
          fontStyle: FontStyle.italic,
          color: Theme.of(context).colorScheme.muted);

  /// Editorial display face (Fraunces) — hero numbers, headlines, hero-sheet
  /// titles.
  static TextStyle editorial(BuildContext context,
      {double size = 56, Color? color, FontWeight weight = FontWeight.w600}) {
    return GoogleFonts.fraunces(
      fontSize: size,
      fontWeight: weight,
      height: 1.05,
      letterSpacing: -1,
      color: color ?? Theme.of(context).colorScheme.onSurface,
    );
  }

  /// Retro CRT readout face (VT323) — big indicator figures like the stat
  /// row. A deliberately different voice from the mono body.
  static TextStyle readout(BuildContext context,
          {double size = 30, Color? color}) =>
      GoogleFonts.vt323(
          fontSize: size,
          color: color ?? Theme.of(context).colorScheme.onSurface);

  /// Data voice — IBM Plex Mono. Every time, price, count and id speaks
  /// mono: the ledger face of the print record.
  static TextStyle data(BuildContext context,
          {double size = 13,
          Color? color,
          FontWeight weight = FontWeight.w500,
          double letterSpacing = 0}) =>
      GoogleFonts.ibmPlexMono(
          fontSize: size,
          fontWeight: weight,
          letterSpacing: letterSpacing,
          color: color ?? Theme.of(context).colorScheme.onSurface);

  /// Mono micro-label — eyebrows, section titles, field labels.
  /// Uppercase at the call site.
  static TextStyle label(BuildContext context,
          {double size = 11,
          Color? color,
          FontWeight weight = FontWeight.w600}) =>
      GoogleFonts.ibmPlexMono(
          fontSize: size,
          fontWeight: weight,
          letterSpacing: 1.8,
          color: color ?? Theme.of(context).colorScheme.muted);

  /// Subject → tint family. No green anywhere by design.
  static Color subjectColor(ColorScheme scheme, String subject) =>
      switch (subject) {
        'Mathematics' => scheme.primary,
        'Physics' => scheme.violet,
        'Chemistry' => scheme.purple,
        'Computer Science' => scheme.purple,
        'Biology' => scheme.violet,
        _ => scheme.highlight, // English & the rest
      };
}

extension PPScheme on ColorScheme {
  Color get highlight => tertiary;
  Color get violet => secondary;
  Color get purple => brightness == Brightness.dark
      ? AppTheme._purpleD
      : AppTheme._purpleL;

  Color get card => surfaceContainerHighest;
  Color get border => outline;
  Color get muted => const Color(0xFF6B6B78);
  Color get fill => outline.withValues(alpha: 0.45);
}
