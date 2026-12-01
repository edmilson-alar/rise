import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rise_design/rise_design.dart';
import 'package:rise_l10n/rise_l10n.dart';

import '../auth_state.dart';
import '../problem.dart';
import 'messages.dart';
import 'sign_in_options.dart';

/// New account: only the first name is asked (CUS-1 criterion 6), then PATCH /me.
class FirstNameScreen extends ConsumerStatefulWidget {
  const FirstNameScreen({super.key});

  @override
  ConsumerState<FirstNameScreen> createState() => _FirstNameScreenState();
}

class _FirstNameScreenState extends ConsumerState<FirstNameScreen> {
  final _name = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = context.strings;
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = s.nameRequired);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final me = await ref.read(authGatewayProvider).updateFirstName(name);
      ref.read(authControllerProvider.notifier).profileCompleted(me);
    } on RiseProblem catch (p) {
      if (mounted) setState(() => _error = problemMessage(s, p));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return RiseScreen(
      title: s.nameTitle,
      subtitle: Text(s.nameBody),
      body: [
        RiseTextField(
          label: s.nameLabel,
          controller: _name,
          errorText: _error,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.givenName],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
        ),
      ],
      actions: [RiseButton(label: s.actionContinue, loadingLabel: s.saving, loading: _saving, onPressed: _save)],
    );
  }
}

/// Merchant app: signed in, but no store role (AUTH_NO_ACCESS). Says how to get access.
class NoAccessScreen extends ConsumerWidget {
  const NoAccessScreen({super.key, required this.options});

  final SignInOptions options;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.strings;
    final auth = ref.watch(authControllerProvider);
    final target = auth is NoAccess ? auth.target : '';
    final shown = target.contains('@') ? target : RiseFormat.phone(target);
    return RiseScreen(
      brand: options.brandFor(s),
      brandOnPhone: false,
      title: s.noAccessTitle,
      subtitle: Text(s.noAccessBody(shown)),
      actions: [
        RiseButton.secondary(
          label: s.noAccessAction,
          onPressed: ref.read(authControllerProvider.notifier).restart,
        ),
      ],
    );
  }
}

/// While the stored session is being reopened: the mark, nothing else.
class RiseSplash extends StatelessWidget {
  const RiseSplash({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: RiseMark(size: 72)));
}
