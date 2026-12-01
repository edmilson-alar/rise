import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rise_api/api.dart';
import 'package:rise_auth/rise_auth.dart';
import 'package:rise_design/rise_design.dart';
import 'package:rise_l10n/rise_l10n.dart';

/// Holding screen after sign-in until the courier application (K-03, Sprint 7).
class CourierHome extends ConsumerWidget {
  const CourierHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.strings;
    final auth = ref.watch(authControllerProvider);
    if (auth is! SignedIn) return const RiseSplash();
    final approved = auth.me.roles.any((g) => g.role == Role.courier);
    return RiseScreen(
      title: approved ? s.courierApprovedTitle : s.courierHoldTitle,
      subtitle: Text(approved ? s.courierApprovedBody : s.courierHoldBody),
      actions: [
        RiseButton.secondary(
          label: s.actionSignOut,
          onPressed: ref.read(authControllerProvider.notifier).signOut,
        ),
      ],
    );
  }
}
