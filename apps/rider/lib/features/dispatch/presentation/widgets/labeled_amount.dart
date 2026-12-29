import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class LabeledAmount extends StatelessWidget {
  const LabeledAmount({
    super.key,
    required this.label,
    required this.amount,
    required this.color,
    required this.alignment,
    this.amountSize = 15,
  });

  final String label;
  final String amount;
  final Color color;
  final CrossAxisAlignment alignment;
  final double amountSize;

  @override
  Widget build(BuildContext context) {
    final fittedAlignment = alignment == CrossAxisAlignment.end ? Alignment.centerRight : Alignment.centerLeft;
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: fittedAlignment,
          child: Text(
            amount,
            style: TextStyle(fontSize: amountSize, fontWeight: FontWeight.w600, color: color),
          ),
        ),
      ],
    );
  }
}
