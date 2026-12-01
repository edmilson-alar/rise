import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rise_api/api.dart';
import 'package:rise_design/rise_design.dart';
import 'package:rise_l10n/rise_l10n.dart';

import '../sign_in_flow.dart';
import 'messages.dart';
import 'sign_in_options.dart';
import 'target_screen.dart';

/// C-03 (Rise), K-02 (Rise Courier), M-02 (Rise Merchant): the one-time code.
class CodeScreen extends ConsumerStatefulWidget {
  const CodeScreen({super.key, required this.options});

  final SignInOptions options;

  @override
  ConsumerState<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends ConsumerState<CodeScreen> {
  final _code = TextEditingController();
  bool _resent = false;

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  SignInFlowController get _flow => ref.read(signInFlowProvider.notifier);

  Future<void> _verify() async {
    final length = ref.read(signInFlowProvider).codeLength;
    if (_code.text.length != length) return;
    final ok = await _flow.verify(_code.text);
    if (!mounted || ok) return;
    final p = ref.read(signInFlowProvider).verifyProblem;
    // A wrong or expired code is cleared; after a network failure it stays for a retry.
    if (p != null && !p.isNetwork) _code.clear();
  }

  Future<void> _resend({bool sms = false}) async {
    _code.clear();
    final ok = await _flow.resend(sms: sms);
    if (mounted) setState(() => _resent = ok);
  }

  String _sentLine(RiseStrings s, SignInFlowState f) {
    final target = f.isEmail ? (f.target ?? '') : RiseFormat.phone(f.target ?? '');
    return switch (f.channel) {
      CodeChannel.sms => s.codeSentSms(f.codeLength, target),
      CodeChannel.email => s.codeSentEmail(f.codeLength, target),
      _ => s.codeSentWhatsapp(f.codeLength, target),
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final f = ref.watch(signInFlowProvider);
    final online = ref.watch(onlineProvider);
    final p = f.verifyProblem ?? f.requestProblem;

    final showFieldError = p != null && !p.isNetwork && !f.locked && f.waitSeconds == null;

    Widget? banner;
    if (!online || p?.isNetwork == true) banner = RiseBanner(tone: RiseTone.offline, message: s.errorNetwork);

    final resendRow = <Widget>[
      if (f.waitSeconds != null && !f.locked)
        RiseCountdown(
          key: ValueKey('wait-${f.sendSerial}'),
          seconds: f.waitSeconds!,
          onDone: _flow.resendReady,
          builder: (context, left) => Text(s.tooManyRequests(RiseFormat.duration(left)), style: context.riseSecondary),
        )
      else if (!f.resendReady)
        RiseCountdown(
          key: ValueKey('resend-${f.sendSerial}'),
          seconds: f.resendAfterSeconds,
          onDone: _flow.resendReady,
          builder: (context, left) => Text(s.resendIn(RiseFormat.duration(left)), style: context.riseSecondary),
        )
      else
        Wrap(
          spacing: RiseSpace.lg,
          children: [
            RiseButton.text(label: s.resend, onPressed: f.requesting ? null : () => _resend()),
            if (!f.isEmail && f.channel != CodeChannel.sms)
              RiseButton.text(label: s.useSms, onPressed: f.requesting ? null : () => _resend(sms: true)),
          ],
        ),
    ];

    return RiseScreen(
      brand: widget.options.brandFor(s),
      brandOnPhone: false,
      banner: banner,
      top: Align(
        alignment: Alignment.centerLeft,
        child: RiseButton.text(
          label: f.isEmail ? s.changeEmail : s.changePhone,
          icon: Icons.arrow_back,
          onPressed: () => context.canPop() ? context.pop() : context.go(TargetScreen.path),
        ),
      ),
      title: s.codeTitle,
      subtitle: Text(_sentLine(s, f)),
      body: [
        RiseCodeInput(
          length: f.codeLength,
          controller: _code,
          semanticLabel: s.codeFieldLabel(f.codeLength),
          enabled: !f.locked && !f.verifying,
          errorText: showFieldError ? problemMessage(s, p) : null,
          onChanged: (_) => _flow.clearVerifyProblem(),
          onCompleted: (_) => _verify(),
        ),
        if (f.locked) ...[
          const SizedBox(height: RiseSpace.lg),
          RiseCountdown(
            key: ValueKey('lock-${f.lockSerial}'),
            seconds: f.lockedSeconds!,
            onDone: _flow.lockOver,
            builder: (context, left) =>
                RiseBanner(tone: RiseTone.warning, message: s.codeLocked(RiseFormat.duration(left))),
          ),
        ] else ...[
          const SizedBox(height: RiseSpace.lg),
          if (f.expired && p == null) ...[
            Text(s.codeLockedOver, style: context.riseSecondary),
            const SizedBox(height: RiseSpace.xs),
          ] else if (_resent && !f.resendReady && p == null) ...[
            Text(s.codeResent, style: context.riseSecondary),
            const SizedBox(height: RiseSpace.xs),
          ],
          ...resendRow,
        ],
        if (widget.options.rememberNote) ...[
          const SizedBox(height: RiseSpace.xl),
          Text(s.merchantRemember, style: context.riseSecondary),
        ],
      ],
      actions: [
        RiseButton(
          label: s.confirm,
          loadingLabel: s.confirming,
          loading: f.verifying,
          onPressed: _code.text.length == f.codeLength && !f.locked ? _verify : null,
        ),
      ],
    );
  }
}
