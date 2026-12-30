import '../cards/amansi_badged.dart';
import 'package:flutter/material.dart';
import '../icons/amansi_icon.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_tappable.dart';
import 'amansi_nav_item.dart';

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
                  child: _NavButton(item: items[index], selected: index == currentIndex, onTap: () => onTap(index)),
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
      value: item.badgeCount > 0 ? '${item.badgeCount}' : null,
      excludeSemantics: true,
      child: AmansiTappable(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AmansiBadged(
              count: item.badgeCount,
              child: Container(
                key: selected ? AmansiNavBar.indicatorKey : null,
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AmansiColors.accent : Colors.transparent,
                ),
                child: AmansiIcon(item.icon, size: 22, color: selected ? AmansiColors.textPrimary : color),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AmansiColors.textPrimary : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
