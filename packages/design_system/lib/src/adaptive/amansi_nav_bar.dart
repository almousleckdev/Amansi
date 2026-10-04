import 'package:flutter/material.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_tappable.dart';

class AmansiNavItem {
  const AmansiNavItem({required this.icon, required this.label});

  final AmansiIconData icon;
  final String label;
}

class AmansiNavBar extends StatelessWidget {
  const AmansiNavBar({super.key, required this.currentIndex, required this.onTap, required this.items});

  static const indicatorKey = Key('amansi_nav_bar_indicator');

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AmansiNavItem> items;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AmansiColors.surface,
        border: Border(top: BorderSide(color: AmansiColors.shimmerBase, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 4),
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(
                  child: _NavButton(
                    item: items[index],
                    selected: index == currentIndex,
                    onTap: () => onTap(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});

  final AmansiNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AmansiColors.primary : AmansiColors.textMuted;
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: AmansiTappable(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              key: selected ? AmansiNavBar.indicatorKey : null,
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AmansiColors.primary : Colors.transparent,
              ),
              child: AmansiIcon(item.icon, size: 22, color: selected ? AmansiColors.surface : color),
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
