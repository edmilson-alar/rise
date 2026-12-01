import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rise_design/rise_design.dart';
import 'package:rise_l10n/rise_l10n.dart';

import '../auth_state.dart';
import '../problem.dart';
import '../sign_in_flow.dart';
import 'messages.dart';
import 'sign_in_options.dart';

/// C-02 (Rise), K-01 (Rise Courier), M-01 (Rise Merchant): phone or email, then a code.
class TargetScreen extends ConsumerStatefulWidget {
  const TargetScreen({super.key, required this.options});

  final SignInOptions options;

  static const path = '/sign-in';

  @override
  ConsumerState<TargetScreen> createState() => _TargetScreenState();
}

class _TargetScreenState extends ConsumerState<TargetScreen> {
  final _phone = TextEditingController();
  final _email = TextEditingController();
  bool _useEmail = false;

  @override
  void initState() {
    super.initState();
    _phone.addListener(_rebuild);
    _email.addListener(_rebuild);
  }

  @override
  void dispose() {
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  String get _digits => MozPhoneFormatter.digitsOf(_phone.text);

  // Completeness only; the core decides whether the number or email is valid (BR-1).
  bool get _complete => _useEmail ? _email.text.trim().contains('@') : _digits.length == 9;

  Future<void> _submit() async {
    if (!_complete) return;
    final target = _useEmail ? _email.text.trim() : '+258$_digits';
    final ok = await ref.read(signInFlowProvider.notifier).requestCode(target, isEmail: _useEmail);
    if (ok && mounted) context.push(CodeRoute.path);
  }

  void _switch(bool email) {
    if (email == _useEmail) return;
    setState(() => _useEmail = email);
    ref.read(signInFlowProvider.notifier).waitOver();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final flow = ref.watch(signInFlowProvider);
    final auth = ref.watch(authControllerProvider);
    final online = ref.watch(onlineProvider);
    final o = widget.options;

    final problem = flow.requestProblem;
    final fieldProblem = problem != null && flow.waitSeconds == null && !problem.isNetwork ? problemMessage(s, problem) : null;
    final endedReason = auth is SignedOut ? auth.reason : null;

    Widget? banner;
    if (!online || problem?.isNetwork == true) {
      banner = RiseBanner(tone: RiseTone.offline, message: s.errorNetwork);
    } else if (endedReason != null) {
      banner = RiseBanner(
        tone: endedReason.code == ProblemCode.userBlocked ? RiseTone.danger : RiseTone.info,
        message: problemMessage(s, endedReason),
      );
    }

    return RiseScreen(
      brand: o.brandFor(s),
      banner: banner,
      title: o.longTitle ? s.signInTitle : s.signInTitleShort,
      body: [
        if (o.email == EmailOption.tabs) ...[
          RiseSegmented<bool>(
            options: [(false, s.tabPhone), (true, s.tabEmail)],
            value: _useEmail,
            onChanged: _switch,
          ),
          const SizedBox(height: RiseSpace.lg),
        ],
        if (_useEmail)
          RiseTextField(
            key: const ValueKey('email-field'),
            label: s.emailLabel,
            controller: _email,
            hint: s.channelNoteEmail,
            errorText: fieldProblem,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          )
        else
          RisePhoneField(
            key: const ValueKey('phone-field'),
            label: s.phoneLabel,
            controller: _phone,
            hint: s.channelNoteWhatsapp,
            errorText: fieldProblem,
            onSubmitted: (_) => _submit(),
          ),
        if (flow.waitSeconds != null) ...[
          const SizedBox(height: RiseSpace.lg),
          RiseCountdown(
            key: ValueKey('wait-${flow.sendSerial}'),
            seconds: flow.waitSeconds!,
            onDone: ref.read(signInFlowProvider.notifier).waitOver,
            builder: (context, left) => RiseBanner(
              tone: RiseTone.warning,
              message: problem?.code == ProblemCode.codeLocked
                  ? s.codeLocked(RiseFormat.duration(left))
                  : s.tooManyRequests(RiseFormat.duration(left)),
            ),
          ),
        ],
      ],
      actions: [
        RiseButton(
          label: s.requestCode,
          loadingLabel: s.requesting,
          loading: flow.requesting,
          onPressed: _complete && flow.waitSeconds == null ? _submit : null,
        ),
        if (o.email == EmailOption.link)
          Center(
            child: RiseButton.text(
              label: _useEmail ? s.usePhone : s.useEmail,
              onPressed: () => _switch(!_useEmail),
            ),
          ),
      ],
    );
  }
}

/// Route paths shared by the screens and the router.
abstract final class CodeRoute {
  static const path = '/sign-in/code';
}

/// True while the network answers (drives the offline banner).
final onlineProvider = NotifierProvider<_OnlineNotifier, bool>(_OnlineNotifier.new);

class _OnlineNotifier extends Notifier<bool> {
  @override
  bool build() {
    final online = ref.watch(authGatewayProvider).online;
    void listener() => state = online.value;
    online.addListener(listener);
    ref.onDispose(() => online.removeListener(listener));
    return online.value;
  }
}
