import 'dart:async';
import 'package:flutter/material.dart';
import '../adaptive/amansi_text_button.dart';

class AmansiCountdownLink extends StatefulWidget {
  const AmansiCountdownLink({
    super.key,
    required this.label,
    required this.duration,
    required this.countdownLabelBuilder,
    required this.onPressed,
  });

  final String label;
  final Duration duration;
  final String Function(int) countdownLabelBuilder;
  final VoidCallback? onPressed;

  @override
  State<AmansiCountdownLink> createState() => _AmansiCountdownLinkState();
}

class _AmansiCountdownLinkState extends State<AmansiCountdownLink> {
  Timer? _timer;
  late int _remainingSeconds;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _remainingSeconds = widget.duration.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _remainingSeconds--);
      if (_remainingSeconds <= 0) timer.cancel();
    });
  }

  void _handlePressed() {
    widget.onPressed?.call();
    setState(_startCountdown);
  }

  @override
  Widget build(BuildContext context) {
    final isCountingDown = _remainingSeconds > 0;
    if (isCountingDown) {
      return AmansiTextButton(label: widget.countdownLabelBuilder(_remainingSeconds), onPressed: null);
    }
    return AmansiTextButton(
      label: widget.label,
      onPressed: widget.onPressed == null ? null : _handlePressed,
    );
  }
}
