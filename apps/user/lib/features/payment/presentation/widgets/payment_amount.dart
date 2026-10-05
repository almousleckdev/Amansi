import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../core/money/money_dto.dart';

class PaymentAmount extends StatelessWidget {
  const PaymentAmount({super.key, required this.money, required this.localeName});

  final MoneyDto money;
  final String localeName;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: money.formatAmount(localeName), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800)),
          TextSpan(text: ' ${money.symbol}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        ],
      ),
      style: const TextStyle(color: AmansiColors.textPrimary),
      textAlign: TextAlign.center,
    );
  }
}
