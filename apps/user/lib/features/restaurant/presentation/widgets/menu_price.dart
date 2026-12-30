import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class MenuPrice extends StatelessWidget {
  const MenuPrice({super.key, required this.price, required this.localeName});

  final MoneyDto price;
  final String localeName;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: price.formatAmount(localeName),
        children: [
          TextSpan(
            text: ' ${price.symbol}',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
      maxLines: 1,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
    );
  }
}
