import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiFactRow extends StatelessWidget {
  const AmansiFactRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted)),
        const SizedBox(width: AmansiSpacing.m),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
          ),
        ),
      ],
    ),
  );
}
