import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rise_auth/rise_auth.dart';
import 'package:rise_design/rise_design.dart';
import 'package:rise_l10n/rise_l10n.dart';

/// Signed-in placeholder until the home screen (C-04) arrives.
class CustomerHome extends ConsumerWidget {
  const CustomerHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.strings;
    final auth = ref.watch(authControllerProvider);
    if (auth is! SignedIn) return const RiseSplash();
    final me = auth.me;
    final target = me.phone != null ? RiseFormat.phone(me.phone!) : (me.email ?? '');
    return RiseScreen(
      title: s.customerHomeGreeting(me.firstName),
      subtitle: Text(s.customerHomeBody),
      body: [Text(s.signedInWith(target), style: context.riseSecondary)],
      actions: [
        RiseButton.secondary(
          label: s.actionSignOut,
          onPressed: ref.read(authControllerProvider.notifier).signOut,
        ),
      ],
    );
  }
}
