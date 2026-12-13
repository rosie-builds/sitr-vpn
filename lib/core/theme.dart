import 'package:flutter/material.dart';

/// Deep-ink palette with a mint/violet aurora. Everything in the app draws from here.
class Palette {
  const Palette._();

  static const ink = Color(0xFF05070D);
  static const ink2 = Color(0xFF0A0E18);
  static const surface = Color(0xFF101623);
  static const surfaceHi = Color(0xFF16202F);
  static const mint = Color(0xFF56E3BD);
  static const mintDeep = Color(0xFF1E9E80);
  static const violet = Color(0xFF8F7DFF);
  static const amber = Color(0xFFFFB35C);
  static const rose = Color(0xFFFF6B7A);
  static const text = Color(0xFFEDF2FF);
  static const muted = Color(0xFF8D9AB8);
  static const line = Color(0x1FFFFFFF);

  static const aurora = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [mint, violet],
  );

  static const auroraSoft = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x3356E3BD), Color(0x338F7DFF)],
  );
}

/// Space Grotesk is only used for numbers, so digits stay even and technical.
TextStyle numberStyle({
  double size = 16,
  FontWeight weight = FontWeight.w600,
  Color color = Palette.text,
  double spacing = 0.2,
}) {
  return TextStyle(
    fontFamily: 'Grotesk',
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: spacing,
    fontFeatures: const [FontFeature.tabularFigures()],
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
  );
}

ThemeData buildTheme({required bool ar}) {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.mint,
    brightness: Brightness.dark,
  ).copyWith(
    surface: Palette.ink,
    primary: Palette.mint,
    onPrimary: const Color(0xFF04120E),
    secondary: Palette.violet,
    error: Palette.rose,
  );

  final text = base.textTheme
      .apply(fontFamily: 'Plex', bodyColor: Palette.text, displayColor: Palette.text)
      .copyWith(
        headlineMedium: const TextStyle(
          fontFamily: 'Plex',
          fontSize: 26,
          fontWeight: FontWeight.w600,
          color: Palette.text,
          height: 1.25,
        ),
        titleMedium: const TextStyle(
          fontFamily: 'Plex',
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Palette.text,
        ),
        bodyMedium: const TextStyle(
          fontFamily: 'Plex',
          fontSize: 14,
          height: 1.55,
          color: Palette.text,
        ),
        bodySmall: const TextStyle(
          fontFamily: 'Plex',
          fontSize: 12.5,
          height: 1.5,
          color: Palette.muted,
        ),
        labelSmall: TextStyle(
          fontFamily: 'Plex',
          fontSize: 11,
          letterSpacing: ar ? 0 : 0.6,
          color: Palette.muted,
        ),
      );

  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: Palette.ink,
    textTheme: text,
    splashFactory: InkRipple.splashFactory,
    dividerColor: Palette.line,
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Palette.surfaceHi,
      contentTextStyle: TextStyle(fontFamily: 'Plex', color: Palette.text, fontSize: 13.5),
      behavior: SnackBarBehavior.floating,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
    ),
  );
}
