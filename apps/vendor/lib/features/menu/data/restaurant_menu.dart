import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'dish.dart';
import 'menu_filter.dart';
import 'menu_section.dart';

class RestaurantMenu {
  RestaurantMenu({required List<Dish> dishes, required List<MenuSection> sections, this.categories = const []})
    : dishes = [...dishes]..sort(_byName),
      sections = [...sections]..sort(_byDisplayOrder);

  final List<Dish> dishes;
  final List<MenuSection> sections;
  final List<MenuCategory> categories;

  static int _byName(Dish first, Dish second) {
    final byName = first.name.toLowerCase().compareTo(second.name.toLowerCase());
    return byName != 0 ? byName : first.id.compareTo(second.id);
  }

  static int _byDisplayOrder(MenuSection first, MenuSection second) {
    final byOrder = first.displayOrder.compareTo(second.displayOrder);
    return byOrder != 0 ? byOrder : first.id.compareTo(second.id);
  }

  int count(MenuFilter filter) => dishes.where(filter.accepts).length;

  Dish? dish(String id) => dishes.where((dish) => dish.id == id).firstOrNull;

  Set<String> sectionIdsOf(String dishId) => {
    for (final section in sections)
      if (section.dishIds.contains(dishId)) section.id,
  };

  List<MenuShelf<Dish>> shelves({MenuFilter filter = MenuFilter.all, String search = ''}) {
    final wanted = search.trim().toLowerCase();
    final shown = [
      for (final dish in dishes)
        if (filter.accepts(dish) && dish.name.toLowerCase().contains(wanted)) dish,
    ];
    final placed = {for (final section in sections) ...section.dishIds};
    final loose = [
      for (final dish in shown)
        if (!placed.contains(dish.id)) dish,
    ];
    final categoriesById = {for (final category in categories) category.id: category};
    return arrangeMenu(
      sections: [
        for (final section in sections)
          MenuShelf(
            id: section.id,
            name: section.name,
            dishes: [
              for (final dish in shown)
                if (section.dishIds.contains(dish.id)) dish,
            ],
          ),
      ],
      dishesWithoutSection: [
        for (final category in categories) ...loose.where((dish) => dish.details.categoryId == category.id),
        ...loose.where((dish) => !categoriesById.containsKey(dish.details.categoryId)),
      ],
      categoryOf: (dish) => categoriesById[dish.details.categoryId],
    );
  }

  RestaurantMenu withAvailability(String dishId, {required bool available}) => RestaurantMenu(
    dishes: [for (final dish in dishes) dish.id == dishId ? dish.withAvailability(available: available) : dish],
    sections: sections,
    categories: categories,
  );
}
