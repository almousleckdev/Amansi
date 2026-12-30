import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';

class OfferCountdownBadge extends StatelessWidget {
  const OfferCountdownBadge({super.key, required this.expiresAt});

  final DateTime expiresAt;

  @override
  Widget build(BuildContext context) => TickingBuilder(
    builder: (_, now) => Text(
      formatCountdown(now.isAfter(expiresAt) ? Duration.zero : expiresAt.difference(now)),
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
    ),
  );
}
