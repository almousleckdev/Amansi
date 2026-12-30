import 'package:flutter/material.dart';
import '../adaptive/amansi_tappable.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_category_rail_label.dart';
import 'amansi_count_badge.dart';

class AmansiCategoryRailItem extends StatelessWidget {
  const AmansiCategoryRailItem({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count = 0,
  });

  static const _minHeight = 60.0;

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      value: count > 0 ? '$count' : null,
      excludeSemantics: true,
      child: AmansiTappable(
        onTap: onTap,
        child: Stack(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: _minHeight),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: AmansiSpacing.m),
              decoration: BoxDecoration(color: selected ? AmansiColors.surface : AmansiColors.surfaceMuted),
              child: AmansiCategoryRailLabel(
                label: label,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.25,
                  letterSpacing: 0,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected ? AmansiColors.textPrimary : AmansiColors.textMuted,
                ),
              ),
            ),
            if (count > 0) Positioned(top: 3, right: 3, child: AmansiCountBadge(count: count)),
          ],
        ),
      ),
    );
  }
}
