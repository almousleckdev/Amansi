import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_tappable.dart';

class AmansiFilterChip extends StatelessWidget {
  const AmansiFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.backgroundColor = AmansiColors.surface,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: AmansiTappable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AmansiColors.accent : backgroundColor,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: selected ? AmansiColors.accent : Colors.transparent),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: AmansiColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
