import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'text_field.dart';
import 'theme.dart';
import 'tokens.g.dart';

/// One box per digit over a single hidden field, so paste and SMS autofill fill every
/// box at once (visual-language §5). Calls [onCompleted] when all digits are in.
class RiseCodeInput extends StatefulWidget {
  const RiseCodeInput({
    super.key,
    required this.length,
    required this.controller,
    required this.semanticLabel,
    this.onCompleted,
    this.onChanged,
    this.errorText,
    this.enabled = true,
    this.autofocus = true,
  });

  final int length;
  final TextEditingController controller;
  final String semanticLabel;
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final bool enabled;
  final bool autofocus;

  @override
  State<RiseCodeInput> createState() => _RiseCodeInputState();
}

class _RiseCodeInputState extends State<RiseCodeInput> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(covariant RiseCodeInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  void _onChanged(String value) {
    widget.onChanged?.call(value);
    if (value.length == widget.length) {
      // Let the last box paint before the screen starts verifying.
      scheduleMicrotask(() => widget.onCompleted?.call(value));
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = RiseMetrics.of(context);
    final code = widget.controller.text;
    final hasError = widget.errorText != null;
    final gap = m.audience == RiseAudience.customer ? RiseSpace.sm : RiseSpace.md;

    // Boxes keep the audience size but shrink to fit narrow phones (6-digit staff codes too).
    Widget boxes(double maxWidth) {
      final fit = (maxWidth - gap * (widget.length - 1)) / widget.length;
      final width = fit < m.codeBoxWidth ? fit : m.codeBoxWidth;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < widget.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            _Box(
              digit: i < code.length ? code[i] : '',
              active: widget.enabled && _focus.hasFocus && i == code.length.clamp(0, widget.length - 1),
              error: hasError,
              enabled: widget.enabled,
              width: width,
              height: m.codeBoxHeight,
              digitSize: m.codeDigitSize,
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: widget.semanticLabel,
          textField: true,
          value: code,
          child: Stack(
            children: [
              ExcludeSemantics(child: LayoutBuilder(builder: (context, c) => boxes(c.maxWidth))),
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    key: const ValueKey('rise-code-field'),
                    controller: widget.controller,
                    focusNode: _focus,
                    enabled: widget.enabled,
                    autofocus: widget.autofocus,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    showCursor: false,
                    enableInteractiveSelection: true,
                    inputFormatters: [_CodeFormatter(widget.length)],
                    onChanged: _onChanged,
                    decoration: const InputDecoration.collapsed(hintText: null),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: RiseSpace.sm),
          RiseFieldMessage(widget.errorText!),
        ],
      ],
    );
  }
}

/// Digits only, cut to the code length. A pasted "O seu código é 4821" becomes "4821".
class _CodeFormatter extends TextInputFormatter {
  _CodeFormatter(this.length);

  final int length;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > length) digits = digits.substring(0, length);
    return TextEditingValue(text: digits, selection: TextSelection.collapsed(offset: digits.length));
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.digit,
    required this.active,
    required this.error,
    required this.enabled,
    required this.width,
    required this.height,
    required this.digitSize,
  });

  final String digit;
  final bool active;
  final bool error;
  final bool enabled;
  final double width;
  final double height;
  final double digitSize;

  @override
  Widget build(BuildContext context) {
    final borderColor = error
        ? RiseColors.semanticDanger
        : active
            ? RiseColors.brandInk
            : RiseColors.surfaceBorder;
    return AnimatedContainer(
      duration: const Duration(milliseconds: RiseMotion.fast),
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: enabled ? RiseColors.surfaceBackground : RiseColors.surfaceSunken,
        borderRadius: BorderRadius.circular(RiseRadius.md),
        border: Border.all(color: borderColor, width: error || active ? 2 : 1),
      ),
      child: Text(
        digit,
        style: TextStyle(
          fontFamily: riseFontFamily,
          package: RiseTheme.fontPackage,
          fontSize: digitSize,
          fontWeight: FontWeight.w700,
          color: enabled ? RiseColors.surfaceTextPrimary : RiseColors.neutral400,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
