import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';
import 'tokens.g.dart';

/// Text field with its label above and its error below (never placeholder-only).
class RiseTextField extends StatelessWidget {
  const RiseTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.prefix,
    this.textCapitalization = TextCapitalization.none,
    this.focusNode,
    this.fieldKey,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool autofocus;
  final Widget? prefix;
  final TextCapitalization textCapitalization;
  final FocusNode? focusNode;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    final m = RiseMetrics.of(context);
    final hasError = errorText != null && errorText!.isNotEmpty;
    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(RiseRadius.md),
          borderSide: BorderSide(color: c, width: w),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: context.riseLabel),
        const SizedBox(height: RiseSpace.xs),
        TextField(
          key: fieldKey,
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          autofocus: autofocus,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textCapitalization: textCapitalization,
          style: TextStyle(
            fontFamily: riseFontFamily,
            package: RiseTheme.fontPackage,
            fontSize: m.fieldTextSize,
            fontWeight: FontWeight.w600,
            color: RiseColors.surfaceTextPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: enabled ? RiseColors.surfaceBackground : RiseColors.surfaceSunken,
            constraints: BoxConstraints(minHeight: m.controlHeight),
            contentPadding: EdgeInsets.symmetric(
              horizontal: RiseSpace.md,
              vertical: (m.controlHeight - m.fieldTextSize * 1.25) / 2,
            ),
            prefixIcon: prefix,
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            border: border(RiseColors.surfaceBorder, 1),
            enabledBorder: hasError ? border(RiseColors.semanticDanger, 2) : border(RiseColors.surfaceBorder, 1),
            disabledBorder: border(RiseColors.surfaceBorder, 1),
            focusedBorder: hasError ? border(RiseColors.semanticDanger, 2) : border(RiseColors.brandInk, 2),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: RiseSpace.xs),
          RiseFieldMessage(errorText!),
        ] else if (hint != null) ...[
          const SizedBox(height: RiseSpace.xs),
          Text(
            hint!,
            style: context.riseSecondary.copyWith(
              fontSize: m.audience == RiseAudience.customer ? RiseFontSize.label : RiseFontSize.headline,
            ),
          ),
        ],
      ],
    );
  }
}

/// The error line under a field or code boxes: icon + what went wrong and how to fix it.
class RiseFieldMessage extends StatelessWidget {
  const RiseFieldMessage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final m = RiseMetrics.of(context);
    final size = m.audience == RiseAudience.customer ? RiseFontSize.label : RiseFontSize.headline;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(Icons.error_outline, size: size + 4, color: RiseColors.semanticDanger),
          ),
          const SizedBox(width: RiseSpace.xs),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: riseFontFamily,
                package: RiseTheme.fontPackage,
                fontSize: size,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: RiseColors.semanticDanger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Keeps digits only, at most 9, grouped as `84 123 4567` while typing.
class MozPhoneFormatter extends TextInputFormatter {
  const MozPhoneFormatter();

  static String digitsOf(String text) {
    var digits = text.replaceAll(RegExp(r'\D'), '');
    // A pasted number may carry the country code.
    if (digits.length > 9 && digits.startsWith('258')) digits = digits.substring(3);
    return digits.length > 9 ? digits.substring(0, 9) : digits;
  }

  static String group(String digits) {
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 2 || i == 5) b.write(' ');
      b.write(digits[i]);
    }
    return b.toString();
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = group(digitsOf(newValue.text));
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

/// Phone field with the fixed +258 prefix (visual-language §5). [controller] holds the
/// grouped text; read the digits with [MozPhoneFormatter.digitsOf].
class RisePhoneField extends StatelessWidget {
  const RisePhoneField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final m = RiseMetrics.of(context);
    return RiseTextField(
      label: label,
      controller: controller,
      hint: hint,
      errorText: errorText,
      enabled: enabled,
      autofocus: autofocus,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.telephoneNumberNational],
      inputFormatters: const [MozPhoneFormatter()],
      prefix: Padding(
        padding: const EdgeInsets.only(left: RiseSpace.md, right: RiseSpace.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '+258',
              style: TextStyle(
                fontFamily: riseFontFamily,
                package: RiseTheme.fontPackage,
                fontSize: m.fieldTextSize,
                fontWeight: FontWeight.w600,
                color: RiseColors.surfaceTextSecondary,
              ),
            ),
            const SizedBox(width: RiseSpace.sm),
            Container(width: 1, height: m.fieldTextSize * 1.4, color: RiseColors.surfaceBorder),
          ],
        ),
      ),
    );
  }
}
