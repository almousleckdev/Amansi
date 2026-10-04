import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';

class AmansiDistributionBar extends StatelessWidget {
  const AmansiDistributionBar({super.key, required this.fraction});

  static const fillKey = Key('amansi_distribution_bar_fill');
  static const _height = 8.0;

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(_height / 2),
      child: Container(
        height: _height,
        color: AmansiColors.surfaceMuted,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          child: Container(key: fillKey, color: AmansiColors.primary),
        ),
      ),
    );
  }
}
