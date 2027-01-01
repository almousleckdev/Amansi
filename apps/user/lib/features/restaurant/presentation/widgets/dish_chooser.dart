import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/dish_selection.dart';
import '../../application/draft_dish.dart';
import '../../application/item_selection.dart';
import '../../data/menu_product_dto.dart';
import '../../data/restaurant_menu_dto.dart';
import 'choose_options_dialog.dart';
import 'dish_quantity_action.dart';
import 'item_submission.dart';
import 'menu_section.dart';
import 'menu_sections.dart';
import 'restaurant_menu_sliver.dart';

class DishChooser extends StatefulWidget {
  const DishChooser({super.key, required this.menu, this.selection, this.onAdd, this.onTakeOne, this.header});

  final RestaurantMenuDto menu;
  final DishSelection? selection;
  final ValueChanged<DraftDish>? onAdd;
  final ValueChanged<String>? onTakeOne;
  final Widget? header;

  @override
  State<DishChooser> createState() => _DishChooserState();
}

class _DishChooserState extends State<DishChooser> {
  static const _searchBarHeight = AmansiSearchBar.height + 2 * AmansiSpacing.s;

  final _scroll = ScrollController();
  String _search = '';

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _choose(MenuProductDto product) {
    final add = widget.onAdd;
    if (add == null) return;
    if (product.optionGroups.isEmpty) return add(DraftDish.fromSelection(ItemSelection(product)));
    ChooseOptionsDialog.show(
      context,
      product: product,
      actionLabel: AppLocalizations.of(context).bookingAddDishFor,
      onSubmit: (_, selection) async {
        add(DraftDish.fromSelection(selection));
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
    key: ValueKey('dish-${product.id}'),
    hasChoices: product.optionGroups.isNotEmpty,
    quantity: quantity,
    onAdd: quantity < DraftDish.maxQuantity ? () => _choose(product) : null,
    onRemove: () => widget.onTakeOne?.call(product.id),
    onChoose: () => _choose(product),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final counts = widget.selection?.countByProduct ?? const <String, int>{};
    final readOnly = widget.onAdd == null;
    final header = widget.header;
    return CustomScrollView(
      controller: _scroll,
      slivers: [
        if (header != null) SliverToBoxAdapter(child: header),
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
          hintOf: (product) => product.mustChoose && !readOnly ? l10n.bookingChoiceToMake : null,
          onProductTap: readOnly ? null : _choose,
          productActionBuilder: (product) => _action(product, counts[product.id] ?? 0),
          readOnly: readOnly,
        ),
      ],
    );
  }
}
