import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'menu_category_label.dart';

class MenuCategoryRailItem extends StatelessWidget {
  const MenuCategoryRailItem({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.countInCart = 0,
  });

  static const _minHeight = 60.0;

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int countInCart;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      value: countInCart > 0 ? '$countInCart' : null,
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
              child: MenuCategoryLabel(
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
            if (countInCart > 0) Positioned(top: 3, right: 3, child: AmansiCountBadge(count: countInCart)),
          ],
        ),
      ),
    );
  }
}
