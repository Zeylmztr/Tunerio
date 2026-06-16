import 'package:flutter/material.dart';

/// Tunerio için merkezi renk ve tema tanımları.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0C0D10);

  /// Ana sayfa — gitar ahşabı ile uyumlu, hafif sıcak ton.
  static const Color homeBackground = Color(0xFF1E1B17);
  static const Color homeBackgroundTop = Color(0xFF262219);

  static const Color backgroundElevated = Color(0xFF131519);
  static const Color surface = Color(0xFF1A1D23);
  static const Color surfaceAlt = Color(0xFF23262E);

  /// Akort dışı / vurgu (altın sarısı).
  static const Color accent = Color(0xFFE2A84B);
  static const Color accentLight = Color(0xFFF2CF86);

  /// Akortlu (yeşil).
  static const Color inTune = Color(0xFF5FD08A);

  static const Color textPrimary = Color(0xFFF4F5F7);
  static const Color textSecondary = Color(0xFF8B919C);
  static const Color textFaint = Color(0xFF565B66);

  static const Color gridLine = Color(0x1AFFFFFF);
  static const Color divider = Color(0x14FFFFFF);
}

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.accent,
        secondary: AppColors.accentLight,
        surface: AppColors.surface,
        brightness: Brightness.dark,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
        fontFamily: 'SF Pro Display',
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }
}
