import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class MenuCategoryRailItem extends StatelessWidget {
  const MenuCategoryRailItem({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: AmansiTappable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s, vertical: AmansiSpacing.s + 2),
          decoration: BoxDecoration(
            color: selected ? AmansiColors.primary.withValues(alpha: 0.08) : const Color(0x00000000),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 1.2,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? AmansiColors.primary : AmansiColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
