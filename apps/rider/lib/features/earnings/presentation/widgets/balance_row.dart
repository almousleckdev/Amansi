import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class BalanceRow extends StatelessWidget {
  const BalanceRow({super.key, required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted)),
        ),
        const SizedBox(width: AmansiSpacing.s),
        Text(
          amount,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
        ),
      ],
    );
  }
}
