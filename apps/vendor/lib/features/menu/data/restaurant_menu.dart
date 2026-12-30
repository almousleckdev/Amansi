import 'dish.dart';
import 'menu_filter.dart';
import 'menu_section.dart';
import 'menu_shelf.dart';

class RestaurantMenu {
  RestaurantMenu({required List<Dish> dishes, required List<MenuSection> sections})
    : dishes = [...dishes]..sort(_byName),
      sections = [...sections]..sort(_byDisplayOrder);

  final List<Dish> dishes;
  final List<MenuSection> sections;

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

  List<MenuShelf> shelves({MenuFilter filter = MenuFilter.all, String search = ''}) {
    final wanted = search.trim().toLowerCase();
    final shown = [
      for (final dish in dishes)
        if (filter.accepts(dish) && dish.name.toLowerCase().contains(wanted)) dish,
    ];
    final placed = {for (final section in sections) ...section.dishIds};
    return [
      for (final section in sections)
        MenuShelf(
          id: section.id,
          name: section.name,
          dishes: [
            for (final dish in shown)
              if (section.dishIds.contains(dish.id)) dish,
          ],
        ),
      MenuShelf(
        id: MenuShelf.withoutSectionId,
        name: null,
        dishes: [
          for (final dish in shown)
            if (!placed.contains(dish.id)) dish,
        ],
      ),
    ].where((shelf) => shelf.dishes.isNotEmpty).toList();
  }

  RestaurantMenu withAvailability(String dishId, {required bool available}) => RestaurantMenu(
    dishes: [for (final dish in dishes) dish.id == dishId ? dish.withAvailability(available: available) : dish],
    sections: sections,
  );
}
