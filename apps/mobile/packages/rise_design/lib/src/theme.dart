import 'package:flutter/material.dart';

import 'tokens.g.dart';

/// Material theme built from the Rise tokens. All three apps use it.
abstract final class RiseTheme {
  static const String _fontPackage = 'rise_design';

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: RiseColors.brandPrimary,
      primary: RiseColors.brandPrimary,
      onPrimary: RiseColors.brandOnPrimary,
      surface: RiseColors.surfaceCard,
      onSurface: RiseColors.surfaceTextPrimary,
      error: RiseColors.semanticDanger,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: RiseColors.surfaceBackground,
      fontFamily: riseFontFamily,
      package: _fontPackage,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displaySmall: base.textTheme.displaySmall?.copyWith(fontSize: RiseFontSize.display, fontWeight: FontWeight.w700),
        titleLarge: base.textTheme.titleLarge?.copyWith(fontSize: RiseFontSize.title, fontWeight: FontWeight.w600),
        titleMedium: base.textTheme.titleMedium?.copyWith(fontSize: RiseFontSize.headline, fontWeight: FontWeight.w600),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: RiseFontSize.body),
        labelLarge: base.textTheme.labelLarge?.copyWith(fontSize: RiseFontSize.label, fontWeight: FontWeight.w600),
        bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: RiseFontSize.caption, color: RiseColors.surfaceTextSecondary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: RiseColors.brandPrimary,
          foregroundColor: RiseColors.brandOnPrimary,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(RiseRadius.md)),
        ),
      ),
      cardTheme: CardThemeData(
        color: RiseColors.surfaceCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RiseRadius.md),
          side: const BorderSide(color: RiseColors.surfaceBorder),
        ),
      ),
    );
  }
}
