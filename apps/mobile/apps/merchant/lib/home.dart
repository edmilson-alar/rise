import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rise_auth/rise_auth.dart';
import 'package:rise_design/rise_design.dart';
import 'package:rise_l10n/rise_l10n.dart';

/// Signed-in placeholder until the store selector (M-03) and orders arrive.
class MerchantHome extends ConsumerWidget {
  const MerchantHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.strings;
    final auth = ref.watch(authControllerProvider);
    if (auth is! SignedIn) return const RiseSplash();
    final until = auth.until;
    return RiseScreen(
      title: s.merchantHomeGreeting(auth.me.firstName),
      subtitle: Text(s.merchantHomeBody),
      body: [
        if (until != null) Text(s.merchantSignedInUntil(RiseFormat.date(until)), style: context.riseSecondary),
      ],
      actions: [
        RiseButton.secondary(
          label: s.actionSignOut,
          onPressed: ref.read(authControllerProvider.notifier).signOut,
        ),
      ],
    );
  }
}
