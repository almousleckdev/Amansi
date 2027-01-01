import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/application/item_selection.dart';
import '../../../restaurant/presentation/widgets/item_submission.dart';
import '../../../restaurant/data/menu_product_dto.dart';
import '../../../restaurant/data/restaurant_menu_dto.dart';
import '../../../restaurant/presentation/widgets/choose_options_dialog.dart';
import '../../../restaurant/presentation/widgets/dish_quantity_action.dart';
import '../../../restaurant/presentation/widgets/menu_section.dart';
import '../../../restaurant/presentation/widgets/menu_sections.dart';
import '../../../restaurant/presentation/widgets/restaurant_menu_sliver.dart';
import '../../application/dish_selection.dart';
import '../../application/draft_dish.dart';

class BookingDishesScreen extends StatefulWidget {
  const BookingDishesScreen({super.key, required this.menu, required this.selection});

  final RestaurantMenuDto menu;
  final DishSelection selection;

  @override
  State<BookingDishesScreen> createState() => _BookingDishesScreenState();
}

class _BookingDishesScreenState extends State<BookingDishesScreen> {
  static const _searchBarHeight = AmansiSearchBar.height + 2 * AmansiSpacing.s;

  final _scroll = ScrollController();
  late final DishSelection _selection = widget.selection.copy();
  String _search = '';

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _add(DraftDish dish) => setState(() => _selection.add(dish));

  void _choose(MenuProductDto product) {
    if (product.optionGroups.isEmpty) return _add(DraftDish.fromSelection(ItemSelection(product)));
    ChooseOptionsDialog.show(
      context,
      product: product,
      actionLabel: AppLocalizations.of(context).bookingAddDishFor,
      onSubmit: (_, selection) async {
        _add(DraftDish.fromSelection(selection));
        return const ItemSubmission.added();
      },
    );
  }

  List<MenuSection> _sections(AppLocalizations l10n) {
    final wanted = _search.trim().toLowerCase();
    return [
      for (final section in menuSections(widget.menu, l10n))
        if (section.matching(wanted) case final found when found.products.isNotEmpty) found.atFullPrice(),
    ];
  }

  Widget _action(MenuProductDto product, int quantity) => DishQuantityAction(
    key: ValueKey('booking-dish-${product.id}'),
    hasChoices: product.optionGroups.isNotEmpty,
    quantity: quantity,
    onAdd: quantity < DraftDish.maxQuantity ? () => _choose(product) : null,
    onRemove: () => setState(() => _selection.takeOne(product.id)),
    onChoose: () => _choose(product),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final counts = _selection.countByProduct;
    final total = _selection.total?.format(l10n.localeName);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.bookingChooseDishesTitle),
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          PinnedHeaderSliver(
            child: Container(
              height: _searchBarHeight,
              color: AmansiColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
              child: AmansiSearchBar(
                hintText: l10n.bookingSearchDish,
                onChanged: (value) => setState(() => _search = value),
              ),
            ),
          ),
          RestaurantMenuSliver(
            sections: _sections(l10n),
            scrollController: _scroll,
            pinnedHeight: _searchBarHeight,
            quantitiesInCart: counts,
            hintOf: (product) => product.mustChoose ? l10n.bookingChoiceToMake : null,
            onProductTap: _choose,
            productActionBuilder: (product) => _action(product, counts[product.id] ?? 0),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        loading: false,
        summary: total == null ? null : '${BookingStrings.of(context).dishes(_selection.count)}, $total',
        actionLabel: l10n.bookingAddDishesAction,
        onPressed: _selection.isEmpty && widget.selection.isEmpty ? null : () => Navigator.of(context).pop(_selection),
      ),
    );
  }
}
