import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/menu/data/menu_filter.dart';
import 'package:vendor_app/features/menu/data/restaurant_menu.dart';

import '../../support/test_menu.dart';

void main() {
  final menu = RestaurantMenu(
    dishes: [testDish('Yassa'), testDish('Bissap', available: false), testDish('attiéké'), testDish('Eau')],
    sections: [
      testSection('Boissons', order: 2, dishes: {'bissap'}),
      testSection('Plats', order: 1, dishes: {'yassa', 'attiéké'}),
      testSection('Desserts', order: 3),
    ],
  );

  test('sections follow their order, dishes their name, and the rest comes last', () {
    expect(
      menu.shelves().map((shelf) => (shelf.id, shelf.dishes.map((dish) => dish.name).toList())).toList().toString(),
      [
        ('plats', ['attiéké', 'Yassa']),
        ('boissons', ['Bissap']),
        (MenuShelf.unnamedId, ['Eau']),
      ].toString(),
    );
  });

  test('dishes in no section follow the platform order of their categories', () {
    final menu = RestaurantMenu(
      dishes: [
        testDish('Bissap', category: 'drinks'),
        testDish('Yassa'),
        testDish('Ancien', category: 'retired'),
      ],
      sections: const [],
      categories: const [
        MenuCategory(id: 'meals', name: 'Plats'),
        MenuCategory(id: 'drinks', name: 'Boissons'),
      ],
    );

    expect(menu.shelves().map((shelf) => shelf.name), ['Plats', 'Boissons', null]);
  });

  test('filters and searches, and drops the sections left empty', () {
    expect(menu.shelves(filter: MenuFilter.soldOut).single.dishes.single.name, 'Bissap');
    expect(menu.shelves(search: ' YAS ').single.dishes.single.name, 'Yassa');
    expect(menu.shelves(filter: MenuFilter.available, search: 'bissap'), isEmpty);
    expect(MenuFilter.values.map(menu.count), [4, 3, 1]);
  });

  test('a changed availability keeps the rest of the dish and the menu', () {
    final changed = menu.withAvailability('yassa', available: false);

    expect(changed.dish('yassa')!.available, isFalse);
    expect(changed.dish('yassa')!.price, cfa(3000));
    expect(changed.count(MenuFilter.soldOut), 2);
    expect(changed.sectionIdsOf('yassa'), {'plats'});
  });
}
