import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';

class AmansiAccentGlyph extends StatelessWidget {
  const AmansiAccentGlyph({
    super.key,
    required this.icon,
    required this.filled,
    required this.enabled,
    this.diameter = 26,
    this.iconSize = 18,
  });

  final IconData icon;
  final bool filled;
  final bool enabled;
  final double diameter;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final tone = enabled ? AmansiColors.accent : AmansiColors.shimmerBase;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? tone : AmansiColors.surface,
        border: filled ? null : Border.all(color: tone, width: 1.5),
      ),
      child: SizedBox.square(
        dimension: diameter,
        child: Icon(icon, size: iconSize, color: enabled ? AmansiColors.textPrimary : AmansiColors.textMuted),
      ),
    );
  }
}
