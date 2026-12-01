import 'package:flutter/material.dart';

import 'tokens.g.dart';

/// Who the app is for. Each audience gets its own sizes (docs/design/visual-language.md §6).
enum RiseAudience { customer, merchant, courier }

/// Sizes that differ per audience. Read with `RiseMetrics.of(context)`.
@immutable
class RiseMetrics extends ThemeExtension<RiseMetrics> {
  const RiseMetrics({
    required this.audience,
    required this.controlHeight,
    required this.screenPadding,
    required this.titleSize,
    required this.bodySize,
    required this.buttonTextSize,
    required this.fieldTextSize,
    required this.codeBoxWidth,
    required this.codeBoxHeight,
    required this.codeDigitSize,
  });

  final RiseAudience audience;
  final double controlHeight;
  final double screenPadding;
  final double titleSize;
  final double bodySize;
  final double buttonTextSize;
  final double fieldTextSize;
  final double codeBoxWidth;
  final double codeBoxHeight;
  final double codeDigitSize;

  static const customer = RiseMetrics(
    audience: RiseAudience.customer,
    controlHeight: RiseControl.phone,
    screenPadding: RiseSpace.lg,
    titleSize: RiseFontSize.display,
    bodySize: RiseFontSize.body,
    buttonTextSize: RiseFontSize.headline,
    fieldTextSize: RiseFontSize.headline,
    codeBoxWidth: 64,
    codeBoxHeight: 72,
    codeDigitSize: RiseFontSize.display,
  );

  static const merchant = RiseMetrics(
    audience: RiseAudience.merchant,
    controlHeight: RiseControl.counter,
    screenPadding: RiseSpace.xl,
    titleSize: RiseFontSize.display,
    bodySize: RiseFontSize.bodyLarge,
    buttonTextSize: RiseFontSize.bodyLarge,
    fieldTextSize: RiseFontSize.title,
    codeBoxWidth: 72,
    codeBoxHeight: 84,
    codeDigitSize: RiseFontSize.hero,
  );

  static const courier = RiseMetrics(
    audience: RiseAudience.courier,
    controlHeight: RiseControl.courier,
    screenPadding: RiseSpace.lg,
    titleSize: RiseFontSize.hero,
    bodySize: RiseFontSize.bodyLarge,
    buttonTextSize: RiseFontSize.title,
    fieldTextSize: RiseFontSize.titleLarge,
    codeBoxWidth: 72,
    codeBoxHeight: 88,
    codeDigitSize: RiseFontSize.hero,
  );

  static RiseMetrics of(BuildContext context) => Theme.of(context).extension<RiseMetrics>() ?? customer;

  @override
  RiseMetrics copyWith() => this;

  @override
  RiseMetrics lerp(RiseMetrics? other, double t) => t < 0.5 ? this : (other ?? this);
}

/// Material theme built from the Rise tokens. Pass the app's audience.
abstract final class RiseTheme {
  static const String fontPackage = 'rise_design';

  static ThemeData light([RiseAudience audience = RiseAudience.customer]) {
    final metrics = switch (audience) {
      RiseAudience.customer => RiseMetrics.customer,
      RiseAudience.merchant => RiseMetrics.merchant,
      RiseAudience.courier => RiseMetrics.courier,
    };
    const scheme = ColorScheme.light(
      primary: RiseColors.brandPrimary,
      onPrimary: RiseColors.brandOnPrimary,
      secondary: RiseColors.brandInk,
      onSecondary: RiseColors.neutral0,
      surface: RiseColors.surfaceBackground,
      onSurface: RiseColors.surfaceTextPrimary,
      onSurfaceVariant: RiseColors.surfaceTextSecondary,
      outline: RiseColors.surfaceBorder,
      error: RiseColors.semanticDanger,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: RiseColors.surfaceBackground,
      fontFamily: riseFontFamily,
      package: fontPackage,
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: RiseColors.brandInk,
        selectionColor: RiseColors.brandPrimary,
        selectionHandleColor: RiseColors.brandInk,
      ),
    );

    TextStyle? tune(TextStyle? s, double size, FontWeight weight, [double height = 1.35]) =>
        s?.copyWith(fontSize: size, fontWeight: weight, height: height, color: RiseColors.surfaceTextPrimary);

    return base.copyWith(
      extensions: [metrics],
      textTheme: base.textTheme.copyWith(
        displayMedium: tune(base.textTheme.displayMedium, RiseFontSize.hero, FontWeight.w700, 1.15),
        displaySmall: tune(base.textTheme.displaySmall, RiseFontSize.display, FontWeight.w700, 1.15),
        headlineSmall: tune(base.textTheme.headlineSmall, RiseFontSize.titleLarge, FontWeight.w700, 1.15),
        titleLarge: tune(base.textTheme.titleLarge, RiseFontSize.title, FontWeight.w600, 1.2),
        titleMedium: tune(base.textTheme.titleMedium, RiseFontSize.headline, FontWeight.w600),
        bodyLarge: tune(base.textTheme.bodyLarge, RiseFontSize.bodyLarge, FontWeight.w400),
        bodyMedium: tune(base.textTheme.bodyMedium, RiseFontSize.body, FontWeight.w400),
        labelLarge: tune(base.textTheme.labelLarge, RiseFontSize.label, FontWeight.w600),
        bodySmall: base.textTheme.bodySmall?.copyWith(
          fontSize: RiseFontSize.label,
          color: RiseColors.surfaceTextSecondary,
          height: 1.35,
        ),
      ),
      dividerTheme: const DividerThemeData(color: RiseColors.surfaceBorder, thickness: 1, space: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: RiseColors.brandInk),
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

/// Text styles that scale with the audience (titles, body, field text).
extension RiseTextStyles on BuildContext {
  TextStyle get riseTitle {
    final m = RiseMetrics.of(this);
    return TextStyle(
      fontFamily: riseFontFamily,
      package: RiseTheme.fontPackage,
      fontSize: m.titleSize,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: RiseColors.surfaceTextPrimary,
    );
  }

  TextStyle get riseBody {
    final m = RiseMetrics.of(this);
    return TextStyle(
      fontFamily: riseFontFamily,
      package: RiseTheme.fontPackage,
      fontSize: m.bodySize,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: RiseColors.surfaceTextPrimary,
    );
  }

  TextStyle get riseSecondary => riseBody.copyWith(color: RiseColors.surfaceTextSecondary);

  TextStyle get riseLabel {
    final m = RiseMetrics.of(this);
    return TextStyle(
      fontFamily: riseFontFamily,
      package: RiseTheme.fontPackage,
      fontSize: m.audience == RiseAudience.customer ? RiseFontSize.label : RiseFontSize.headline,
      fontWeight: FontWeight.w600,
      height: 1.3,
      color: RiseColors.surfaceTextPrimary,
    );
  }
}
