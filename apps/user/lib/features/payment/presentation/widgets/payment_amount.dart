import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class PaymentAmount extends StatelessWidget {
  const PaymentAmount({super.key, required this.money, required this.localeName});

  final MoneyDto money;
  final String localeName;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: money.formatAmount(localeName),
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
          ),
          TextSpan(
            text: ' ${money.symbol}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ],
      ),
      style: const TextStyle(color: AmansiColors.textPrimary),
      textAlign: TextAlign.center,
    );
  }
}
