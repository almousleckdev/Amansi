import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';

class AmansiPrice extends StatelessWidget {
  const AmansiPrice({super.key, required this.amount, required this.symbol, this.formerAmount, this.size = 16});

  final String amount;
  final String symbol;
  final String? formerAmount;
  final double size;

  @override
  Widget build(BuildContext context) {
    final former = formerAmount;
    return Text.rich(
      TextSpan(
        text: amount,
        children: [
          TextSpan(
            text: ' $symbol',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
          if (former != null) ...[
            const TextSpan(text: '  '),
            TextSpan(
              text: former,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AmansiColors.textMuted,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ],
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
    );
  }
}
