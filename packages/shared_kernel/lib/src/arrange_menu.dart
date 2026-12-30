import 'menu_category.dart';
import 'menu_shelf.dart';

List<MenuShelf<D>> arrangeMenu<D>({
  required Iterable<MenuShelf<D>> sections,
  required Iterable<D> dishesWithoutSection,
  required MenuCategory? Function(D dish) categoryOf,
}) {
  String keyOf(String name) => name.trim().toLowerCase();
  final shelves = [
    for (final section in sections) MenuShelf(id: section.id, name: section.name, dishes: [...section.dishes]),
  ];
  final byName = {
    for (final shelf in shelves.reversed)
      if (shelf.name case final name?) keyOf(name): shelf,
  };
  final unnamed = <D>[];
  for (final dish in dishesWithoutSection) {
    final category = categoryOf(dish);
    if (category == null) {
      unnamed.add(dish);
      continue;
    }
    byName
        .putIfAbsent(keyOf(category.name), () {
          final shelf = MenuShelf<D>(id: category.id, name: category.name, dishes: []);
          shelves.add(shelf);
          return shelf;
        })
        .dishes
        .add(dish);
  }
  return [
    ...shelves,
    MenuShelf(id: MenuShelf.unnamedId, name: null, dishes: unnamed),
  ].where((shelf) => shelf.dishes.isNotEmpty).toList();
}
