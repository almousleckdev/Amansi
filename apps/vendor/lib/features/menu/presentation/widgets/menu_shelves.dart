import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dish.dart';
import 'dish_row.dart';

class MenuShelves extends StatefulWidget {
  const MenuShelves({super.key, required this.shelves, required this.onRefresh, required this.onDishTap});

  final List<MenuShelf<Dish>> shelves;
  final Future<void> Function() onRefresh;
  final ValueChanged<Dish>? onDishTap;

  @override
  State<MenuShelves> createState() => _MenuShelvesState();
}

class _MenuShelvesState extends State<MenuShelves> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final open = widget.onDishTap;
    return ColoredBox(
      color: AmansiColors.surface,
      child: AmansiRefreshableList.slivers(
        controller: _scroll,
        onRefresh: widget.onRefresh,
        slivers: [
          if (widget.shelves.isEmpty)
            SliverToBoxAdapter(
              child: AmansiEmptyState(icon: AmansiIcons.search, title: l10n.menuNoResultTitle),
            )
          else
            AmansiMenuSliver(
              scrollController: _scroll,
              sections: [
                for (final shelf in widget.shelves)
                  AmansiMenuSection(
                    id: shelf.id,
                    title: shelf.name ?? l10n.menuOtherDishes,
                    tiles: [
                      for (final dish in shelf.dishes)
                        DishRow(
                          key: ValueKey('${shelf.id}-${dish.id}'),
                          dish: dish,
                          onTap: open == null ? null : () => open(dish),
                        ),
                    ],
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
