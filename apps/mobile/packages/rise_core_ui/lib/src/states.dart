import 'package:flutter/material.dart';
import 'package:rise_design/rise_design.dart';
import 'package:rise_l10n/rise_l10n.dart';

/// A pulsing block in the shape of the content that is loading. Never a spinner for lists.
class RiseSkeleton extends StatefulWidget {
  const RiseSkeleton({super.key, this.width, this.height = 16, this.radius = RiseRadius.sm});

  final double? width;
  final double height;
  final double radius;

  @override
  State<RiseSkeleton> createState() => _RiseSkeletonState();
}

class _RiseSkeletonState extends State<RiseSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

  @override
  void initState() {
    super.initState();
    // Respect "reduce motion": a still block is just as clear.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !MediaQuery.disableAnimationsOf(context)) _c.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: Tween(begin: 1.0, end: 0.55).animate(_c),
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: RiseColors.surfaceSunken,
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

/// Skeleton for a list of rows: title line and a shorter detail line per row.
class RiseSkeletonList extends StatelessWidget {
  const RiseSkeletonList({super.key, this.rows = 5});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.strings.stateLoading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < rows; i++) ...[
            const SizedBox(height: RiseSpace.md),
            RiseSkeleton(width: i.isEven ? 220 : 180, height: 18),
            const SizedBox(height: RiseSpace.xs),
            const RiseSkeleton(width: 120, height: 14),
            const SizedBox(height: RiseSpace.md),
            const Divider(),
          ],
        ],
      ),
    );
  }
}

/// Empty: what this is, why it is empty and the next action.
class RiseEmptyState extends StatelessWidget {
  const RiseEmptyState({super.key, required this.title, required this.message, this.actionLabel, this.onAction});

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => RiseScreen(
        title: title,
        subtitle: Text(message),
        actions: [if (actionLabel != null) RiseButton(label: actionLabel!, onPressed: onAction)],
      );
}

/// Error: what went wrong and "Tentar de novo".
class RiseErrorState extends StatelessWidget {
  const RiseErrorState({super.key, this.title, this.message, required this.onRetry, this.retrying = false});

  final String? title;
  final String? message;
  final VoidCallback onRetry;
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return RiseScreen(
      title: title ?? s.stateErrorTitle,
      subtitle: Text(message ?? s.stateErrorBody),
      actions: [RiseButton(label: s.actionTryAgain, onPressed: onRetry, loading: retrying)],
    );
  }
}

/// Offline: a warning banner at the top of the screen.
class RiseOfflineBanner extends StatelessWidget {
  const RiseOfflineBanner({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) =>
      RiseBanner(tone: RiseTone.offline, message: message ?? context.strings.stateOffline);
}

/// No permission: what is missing and how to get it.
class RiseNoPermission extends StatelessWidget {
  const RiseNoPermission({super.key, this.title, this.message, this.actionLabel, this.onAction});

  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return RiseScreen(
      title: title ?? s.stateNoPermissionTitle,
      subtitle: Text(message ?? s.stateNoPermissionBody),
      actions: [
        if (actionLabel != null && onAction != null) RiseButton.secondary(label: actionLabel!, onPressed: onAction),
      ],
    );
  }
}

/// Forced update: the core says this version is too old (APP_UPDATE_REQUIRED).
class RiseForcedUpdate extends StatelessWidget {
  const RiseForcedUpdate({super.key, this.minimumVersion, required this.onUpdate});

  final String? minimumVersion;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return RiseScreen(
      title: s.updateTitle,
      subtitle: Text(minimumVersion == null ? s.updateBodyNoVersion : s.updateBody(minimumVersion!)),
      body: const [Align(alignment: Alignment.centerLeft, child: RiseMark(size: 64))],
      actions: [RiseButton(label: s.actionUpdate, onPressed: onUpdate)],
    );
  }
}
