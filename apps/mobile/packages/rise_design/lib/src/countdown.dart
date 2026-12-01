import 'dart:async';

import 'package:flutter/widgets.dart';

/// Counts down whole seconds and rebuilds every second. Restart it by giving it a new key.
/// Used for "Reenviar código em 0:27" and for lock countdowns.
class RiseCountdown extends StatefulWidget {
  const RiseCountdown({super.key, required this.seconds, required this.builder, this.onDone});

  final int seconds;
  final Widget Function(BuildContext context, int remaining) builder;
  final VoidCallback? onDone;

  /// `4:59`, `0:07`.
  static String format(int seconds) {
    final s = seconds < 0 ? 0 : seconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  State<RiseCountdown> createState() => _RiseCountdownState();
}

class _RiseCountdownState extends State<RiseCountdown> {
  late int _remaining = widget.seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(covariant RiseCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seconds != widget.seconds) {
      _remaining = widget.seconds;
      _start();
    }
  }

  void _start() {
    _timer?.cancel();
    if (_remaining <= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone?.call());
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _remaining--);
      if (_remaining <= 0) {
        t.cancel();
        widget.onDone?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _remaining);
}
