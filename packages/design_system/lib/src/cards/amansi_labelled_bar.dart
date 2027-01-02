import 'package:flutter/widgets.dart';

import '../layout/amansi_row_trailing.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_distribution_bar.dart';

class AmansiLabelledBar extends StatelessWidget {
  const AmansiLabelledBar({super.key, required this.label, required this.value, required this.fraction, this.detail});

  static const _style = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary);

  final String label;
  final String value;
  final double fraction;
  final String? detail;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AmansiSpacing.xs,
    children: [
      Row(
        spacing: AmansiSpacing.s,
        children: [
          Expanded(child: Text(label, style: _style)),
          AmansiRowTrailing(child: Text(value, style: _style)),
        ],
      ),
      AmansiDistributionBar(fraction: fraction),
      if (detail case final detail?) Text(detail, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
    ],
  );
}
