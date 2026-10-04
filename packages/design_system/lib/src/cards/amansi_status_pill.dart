import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

enum AmansiStatusTone { positive, negative, neutral }

class AmansiStatusPill extends StatelessWidget {
  const AmansiStatusPill({super.key, required this.label, required this.tone});

  final String label;
  final AmansiStatusTone tone;

  Color get _color => switch (tone) {
        AmansiStatusTone.positive => AmansiColors.success,
        AmansiStatusTone.negative => AmansiColors.danger,
        AmansiStatusTone.neutral => AmansiColors.primary,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s + AmansiSpacing.xs, vertical: AmansiSpacing.xs),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: _color, fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.5),
      ),
    );
  }
}
