import '../../../menu/data/menu_section.dart';
import '../../../menu/data/restaurant_menu.dart';
import '../../data/promotion_selection.dart';
import '../../data/selection_kind.dart';

class PromotedDishes {
  const PromotedDishes({this.groupIds = const {}, this.dishIds = const {}});

  factory PromotedDishes.of(PromotionSelection selection) => switch (selection.kind) {
    SelectionKind.menu => const PromotedDishes(),
    SelectionKind.groups => PromotedDishes(groupIds: selection.itemIds.toSet()),
    SelectionKind.dishes => PromotedDishes(dishIds: selection.itemIds.toSet()),
  };

  final Set<String> groupIds;
  final Set<String> dishIds;

  Set<String> idsIn(RestaurantMenu menu) {
    final chosen = {
      ...dishIds,
      for (final section in menu.sections)
        if (groupIds.contains(section.id)) ...section.dishIds,
    };
    return {
      for (final dish in menu.dishes)
        if (chosen.contains(dish.id)) dish.id,
    };
  }

  PromotionSelection selectionIn(RestaurantMenu menu) {
    final groups = [
      for (final section in menu.sections)
        if (groupIds.contains(section.id)) section.id,
    ];
    return dishIds.isEmpty && groups.isNotEmpty
        ? PromotionSelection(SelectionKind.groups, groups)
        : PromotionSelection(SelectionKind.dishes, idsIn(menu).toList());
  }

  PromotedDishes toggleGroup(MenuSection group, RestaurantMenu menu) =>
      groupIds.contains(group.id) || idsIn(menu).containsAll(group.dishIds)
      ? _without(group.dishIds, menu)
      : PromotedDishes(groupIds: {...groupIds, group.id}, dishIds: dishIds.difference(group.dishIds));

  PromotedDishes toggleDish(String dishId, RestaurantMenu menu) => idsIn(menu).contains(dishId)
      ? _without({dishId}, menu)
      : PromotedDishes(groupIds: groupIds, dishIds: {...dishIds, dishId});

  PromotedDishes _without(Set<String> removed, RestaurantMenu menu) {
    final opened = [
      for (final section in menu.sections)
        if (groupIds.contains(section.id) && section.dishIds.intersection(removed).isNotEmpty) section,
    ];
    return PromotedDishes(
      groupIds: groupIds.difference({for (final section in opened) section.id}),
      dishIds: {...dishIds, for (final section in opened) ...section.dishIds}.difference(removed),
    );
  }
}
