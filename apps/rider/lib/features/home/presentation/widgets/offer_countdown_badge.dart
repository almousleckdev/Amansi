import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/clock_provider.dart';
import '../../../dispatch/presentation/widgets/countdown_format.dart';

class OfferCountdownBadge extends ConsumerStatefulWidget {
  const OfferCountdownBadge({super.key, required this.expiresAt});

  final DateTime expiresAt;

  @override
  ConsumerState<OfferCountdownBadge> createState() => _OfferCountdownBadgeState();
}

class _OfferCountdownBadgeState extends ConsumerState<OfferCountdownBadge> {
  Timer? _ticker;

  Duration get _remaining {
    final remaining = widget.expiresAt.difference(ref.read(clockProvider)());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      formatCountdown(_remaining),
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
    );
  }
}
