import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/menu_filter.dart';
import '../../data/restaurant_menu.dart';

class MenuFilterBar extends StatelessWidget {
  const MenuFilterBar({super.key, required this.menu, required this.selected, required this.onSelected});

  final RestaurantMenu menu;
  final MenuFilter selected;
  final ValueChanged<MenuFilter> onSelected;

  String _label(AppLocalizations l10n, MenuFilter filter) => switch (filter) {
    MenuFilter.all => l10n.menuFilterAll(menu.count(filter)),
    MenuFilter.available => l10n.menuFilterAvailable(menu.count(filter)),
    MenuFilter.soldOut => l10n.menuFilterSoldOut(menu.count(filter)),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      color: AmansiColors.surface,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
        child: Row(
          spacing: AmansiSpacing.s,
          children: [
            for (final filter in MenuFilter.values)
              AmansiFilterChip(
                label: _label(l10n, filter),
                selected: filter == selected,
                backgroundColor: AmansiColors.surfaceMuted,
                onTap: () => onSelected(filter),
              ),
          ],
        ),
      ),
    );
  }
}
