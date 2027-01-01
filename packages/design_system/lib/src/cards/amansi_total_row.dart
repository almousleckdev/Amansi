import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiTotalRow extends StatelessWidget {
  const AmansiTotalRow({super.key, required this.label, required this.amount, this.fontSize = 18});

  final String label;
  final String amount;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary);
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: Text(amount, textAlign: TextAlign.end, style: style),
        ),
      ],
    );
  }
}
