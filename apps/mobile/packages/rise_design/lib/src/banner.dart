import 'package:flutter/material.dart';

import 'theme.dart';
import 'tokens.g.dart';

enum RiseTone { info, success, warning, danger, offline }

/// Inline banner: 4 px rule in the status colour, soft background, icon, one sentence and
/// an optional action. For errors that need an action, offline and locks (no toasts).
class RiseBanner extends StatelessWidget {
  const RiseBanner({
    super.key,
    required this.tone,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.trailing,
  });

  final RiseTone tone;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Extra content after the message, for example a countdown.
  final Widget? trailing;

  static (Color, Color, IconData) look(RiseTone tone) => switch (tone) {
        RiseTone.info => (RiseColors.semanticInfo, RiseColors.semanticInfoSoft, Icons.info_outline),
        RiseTone.success => (RiseColors.semanticSuccess, RiseColors.semanticSuccessSoft, Icons.check_circle_outline),
        RiseTone.warning => (RiseColors.semanticWarning, RiseColors.semanticWarningSoft, Icons.schedule),
        RiseTone.danger => (RiseColors.semanticDanger, RiseColors.semanticDangerSoft, Icons.error_outline),
        RiseTone.offline => (RiseColors.semanticWarning, RiseColors.semanticWarningSoft, Icons.wifi_off),
      };

  @override
  Widget build(BuildContext context) {
    final (rule, soft, icon) = look(tone);
    final m = RiseMetrics.of(context);
    final text = context.riseBody.copyWith(
      fontSize: m.audience == RiseAudience.customer ? RiseFontSize.body : RiseFontSize.headline,
      fontWeight: FontWeight.w600,
    );
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: soft,
          border: Border(left: BorderSide(color: rule, width: 4)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(RiseSpace.md, RiseSpace.sm, RiseSpace.md, RiseSpace.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(icon, color: rule, size: (text.fontSize ?? 16) + 4),
              ),
              const SizedBox(width: RiseSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(message, style: text),
                    ?trailing,
                    if (actionLabel != null && onAction != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: onAction,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(48, 40),
                            foregroundColor: RiseColors.brandInk,
                            textStyle: text.copyWith(decoration: TextDecoration.underline),
                          ),
                          child: Text(actionLabel!),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
