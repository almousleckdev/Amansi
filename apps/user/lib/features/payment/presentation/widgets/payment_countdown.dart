import 'dart:async';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';

class PaymentCountdown extends ConsumerStatefulWidget {
  const PaymentCountdown({super.key, required this.deadline, required this.onExpired});

  final DateTime deadline;
  final VoidCallback onExpired;

  @override
  ConsumerState<PaymentCountdown> createState() => _PaymentCountdownState();
}

class _PaymentCountdownState extends ConsumerState<PaymentCountdown> {
  Timer? _timer;
  late Duration _remaining;
  bool _expired = false;

  @override
  void initState() {
    super.initState();
    _remaining = _remainingNow();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  Duration _remainingNow() {
    final left = widget.deadline.difference(ref.read(clockProvider)());
    return left.isNegative ? Duration.zero : left;
  }

  void _tick() {
    setState(() => _remaining = _remainingNow());
    if (_remaining == Duration.zero && !_expired) {
      _expired = true;
      _timer?.cancel();
      widget.onExpired();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formatted {
    final minutes = _remaining.inMinutes.toString().padLeft(2, '0');
    final seconds = (_remaining.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      AppLocalizations.of(context).paymentTimeLeft(_formatted),
      style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14, letterSpacing: 1),
    );
  }
}
