import 'package:flutter/material.dart';

import 'theme.dart';
import 'tokens.g.dart';

enum RiseButtonVariant { primary, secondary, text }

/// The Rise button. Primary is the one yellow thing on a screen (visual-language §5).
///
/// While [loading], it shows a small spinner and [loadingLabel], keeps its size and
/// ignores taps. A null [onPressed] disables it.
class RiseButton extends StatelessWidget {
  const RiseButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = RiseButtonVariant.primary,
    this.loading = false,
    this.loadingLabel,
    this.expand = true,
    this.icon,
  });

  const RiseButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.loadingLabel,
    this.expand = true,
    this.icon,
  }) : variant = RiseButtonVariant.secondary;

  const RiseButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.loadingLabel,
    this.expand = false,
    this.icon,
  }) : variant = RiseButtonVariant.text;

  final String label;
  final VoidCallback? onPressed;
  final RiseButtonVariant variant;
  final bool loading;
  final String? loadingLabel;
  final bool expand;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final m = RiseMetrics.of(context);
    final enabled = onPressed != null && !loading;
    final disabledLook = onPressed == null && !loading;

    final (Color fill, Color fg, BorderSide side) = switch (variant) {
      RiseButtonVariant.primary => disabledLook
          ? (RiseColors.surfaceSunken, RiseColors.neutral400, BorderSide.none)
          : (RiseColors.brandPrimary, RiseColors.brandOnPrimary, BorderSide.none),
      RiseButtonVariant.secondary => (
          RiseColors.surfaceBackground,
          disabledLook ? RiseColors.neutral400 : RiseColors.brandInk,
          BorderSide(color: disabledLook ? RiseColors.surfaceBorder : RiseColors.brandInk, width: 1.5),
        ),
      RiseButtonVariant.text => (
          Colors.transparent,
          disabledLook ? RiseColors.neutral400 : RiseColors.brandInk,
          BorderSide.none,
        ),
    };

    final isText = variant == RiseButtonVariant.text;
    final textStyle = TextStyle(
      fontFamily: riseFontFamily,
      package: RiseTheme.fontPackage,
      fontSize: isText ? (m.bodySize) : m.buttonTextSize,
      fontWeight: FontWeight.w600,
      color: fg,
      decoration: isText ? TextDecoration.underline : null,
      decorationColor: fg,
    );

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          SizedBox.square(
            dimension: m.buttonTextSize,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
          ),
          const SizedBox(width: RiseSpace.sm),
        ] else if (icon != null) ...[
          Icon(icon, color: fg, size: m.buttonTextSize + 4),
          const SizedBox(width: RiseSpace.xs),
        ],
        Flexible(
          child: Text(
            loading ? (loadingLabel ?? label) : label,
            style: textStyle,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ),
      ],
    );

    final minHeight = isText ? 48.0 : m.controlHeight;
    final pressedFill = variant == RiseButtonVariant.primary
        ? RiseColors.brandPrimaryPressed
        : RiseColors.surfaceSunken;

    return Semantics(
      button: true,
      enabled: enabled,
      label: loading ? (loadingLabel ?? label) : label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight, minWidth: expand ? double.infinity : 48),
        child: Material(
          color: fill,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(RiseRadius.md), side: side),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            highlightColor: pressedFill,
            splashColor: Colors.transparent,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isText ? 0 : RiseSpace.lg, vertical: RiseSpace.xs),
              child: Center(widthFactor: expand ? null : 1, child: content),
            ),
          ),
        ),
      ),
    );
  }
}
