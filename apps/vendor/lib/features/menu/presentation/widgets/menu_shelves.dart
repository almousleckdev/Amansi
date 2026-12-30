import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dish.dart';
import '../../data/menu_shelf.dart';
import 'dish_row.dart';

class MenuShelves extends StatefulWidget {
  const MenuShelves({super.key, required this.shelves, required this.onRefresh, required this.onDishTap});

  final List<MenuShelf> shelves;
  final Future<void> Function() onRefresh;
  final ValueChanged<Dish>? onDishTap;

  @override
  State<MenuShelves> createState() => _MenuShelvesState();
}

class _MenuShelvesState extends State<MenuShelves> {
  String? _chosenId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shelves = widget.shelves;
    final shelf = shelves.where((shelf) => shelf.id == _chosenId).firstOrNull ?? shelves.firstOrNull;
    final open = widget.onDishTap;
    return ColoredBox(
      color: AmansiColors.surface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shelves.length > 1)
            SizedBox(
              width: AmansiCategoryRail.width,
              child: AmansiCategoryRail(
                entries: [
                  for (final shelf in shelves)
                    AmansiCategoryRailEntry(id: shelf.id, label: shelf.name ?? l10n.menuOtherDishes),
                ],
                selectedId: shelf?.id,
                onSelected: (id) => setState(() => _chosenId = id),
              ),
            ),
          Expanded(
            child: AmansiRefreshableList(
              key: ValueKey(shelf?.id),
              onRefresh: widget.onRefresh,
              children: [
                if (shelf == null) AmansiEmptyState(icon: AmansiIcons.search, title: l10n.menuNoResultTitle),
                for (final dish in shelf?.dishes ?? const <Dish>[]) ...[
                  DishRow(key: ValueKey(dish.id), dish: dish, onTap: open == null ? null : () => open(dish)),
                  const AmansiDivider(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
