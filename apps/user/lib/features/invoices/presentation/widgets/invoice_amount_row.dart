import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class InvoiceAmountRow extends StatelessWidget {
  const InvoiceAmountRow({
    super.key,
    required this.label,
    required this.money,
    required this.localeName,
    this.strong = false,
  });

  final String label;
  final MoneyDto money;
  final String localeName;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: strong ? 15 : 14,
      color: strong ? AmansiColors.textPrimary : AmansiColors.textMuted,
      fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(money.format(localeName), style: style),
        ],
      ),
    );
  }
}
