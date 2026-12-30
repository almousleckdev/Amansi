import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_tappable.dart';

class AmansiOptionChip extends StatelessWidget {
  const AmansiOptionChip({super.key, required this.label, required this.selected, required this.onTap, this.extra});

  static const _minHeight = 40.0;
  static const _selectedTint = 0.16;

  final String label;
  final String? extra;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final extra = this.extra;
    final enabled = onTap != null;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: AmansiTappable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: _minHeight),
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
          decoration: BoxDecoration(
            color: selected
                ? Color.alphaBlend(AmansiColors.accent.withValues(alpha: _selectedTint), AmansiColors.surface)
                : AmansiColors.surfaceMuted,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? AmansiColors.accent : AmansiColors.surfaceMuted, width: 1.5),
          ),
          child: Text.rich(
            TextSpan(
              text: label,
              children: [
                if (extra != null)
                  TextSpan(
                    text: '  $extra',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AmansiColors.messageWarning,
                    ),
                  ),
              ],
            ),
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: enabled || selected ? AmansiColors.textPrimary : AmansiColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
