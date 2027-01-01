import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/menu/data/restaurant_menu.dart';
import 'package:vendor_app/features/promotions/data/selection_kind.dart';
import 'package:vendor_app/features/promotions/presentation/drafts/promoted_dishes.dart';

import '../../support/test_menu.dart';

void main() {
  final mains = testSection('Plats', dishes: {'yassa', 'mafé'});
  final drinks = testSection('Boissons', order: 1, dishes: {'bissap'});
  final menu = RestaurantMenu(
    dishes: [testDish('Yassa'), testDish('Mafé'), testDish('Bissap')],
    sections: [mains, drinks],
    categories: const [],
  );

  test('whole groups stay groups, so a dish added later is included', () {
    final chosen = const PromotedDishes().toggleGroup(mains, menu).toggleGroup(drinks, menu);
    final selection = chosen.selectionIn(menu);
    expect(selection.kind, SelectionKind.groups);
    expect(selection.itemIds, ['plats', 'boissons']);
    expect(chosen.idsIn(menu), {'yassa', 'mafé', 'bissap'});
  });

  test('taking one dish out of a group keeps the others by name', () {
    final chosen = const PromotedDishes().toggleGroup(mains, menu).toggleDish('yassa', menu);
    final selection = chosen.selectionIn(menu);
    expect(selection.kind, SelectionKind.dishes);
    expect(selection.itemIds, ['mafé']);
  });

  test('a group and a single dish become a list of dishes', () {
    final selection = const PromotedDishes().toggleGroup(mains, menu).toggleDish('bissap', menu).selectionIn(menu);
    expect(selection.kind, SelectionKind.dishes);
    expect(selection.itemIds.toSet(), {'yassa', 'mafé', 'bissap'});
  });

  test('a group whose dishes were all chosen one by one is cleared in one tap', () {
    final chosen = const PromotedDishes().toggleDish('yassa', menu).toggleDish('mafé', menu).toggleGroup(mains, menu);
    expect(chosen.idsIn(menu), isEmpty);
    expect(chosen.selectionIn(menu).isEmpty, isTrue);
  });

  test('a dish that left the menu is no longer chosen', () {
    expect(const PromotedDishes(dishIds: {'yassa', 'retiré'}).selectionIn(menu).itemIds, ['yassa']);
  });
}
