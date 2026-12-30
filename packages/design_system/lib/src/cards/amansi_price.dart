import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';

class AmansiPrice extends StatelessWidget {
  const AmansiPrice({super.key, required this.amount, required this.symbol});

  final String amount;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: amount,
        children: [
          TextSpan(
            text: ' $symbol',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
      maxLines: 1,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
    );
  }
}
