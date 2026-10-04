import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/data/restaurant_menu_dto.dart';

Map<String, dynamic> _menuJson() => {
      'location': {
        'id': 'loc-1',
        'name': 'Chez Fatou - ACI 2000',
        'address': 'ACI 2000',
        'city': 'Bamako',
        'province': 'District',
        'latitude': 12.6392,
        'longitude': -8.0029,
        'phoneNumber': '+22370000000',
        'openingHours': [],
        'business': {'id': 'biz-1', 'displayName': 'Chez Fatou', 'logoUrl': null, 'type': 'RESTAURANT'},
        'availability': 'OPEN',
        'nextOpensAt': null,
        'distanceMeters': null,
        'deliverable': null,
        'canOrder': true,
        'cannotOrderReason': null,
      },
      'menuGroups': [
        {
          'id': 'g-1',
          'name': 'Burgers',
          'products': [
            {
              'id': 'p-1',
              'name': 'Cheeseburger',
              'description': 'Beef and cheese',
              'price': {'amountMinorUnits': 2500, 'currency': 'XOF'},
              'category': {'id': 'c-1', 'name': 'Fast food'},
              'images': ['https://x/burger.png'],
              'optionGroups': [
                {
                  'id': 'og-1',
                  'name': 'Size',
                  'required': true,
                  'minSelections': 1,
                  'maxSelections': 1,
                  'options': [
                    {'id': 'o-1', 'name': 'Regular', 'priceDelta': {'amountMinorUnits': 0, 'currency': 'XOF'}},
                    {'id': 'o-2', 'name': 'Large', 'priceDelta': {'amountMinorUnits': 500, 'currency': 'XOF'}},
                  ],
                },
              ],
            },
          ],
        },
      ],
      'uncategorized': [
        {
          'id': 'p-2',
          'name': 'Water',
          'description': null,
          'price': {'amountMinorUnits': 300, 'currency': 'XOF'},
          'category': {'id': 'c-2', 'name': 'Drinks'},
          'images': <String>[],
          'optionGroups': <Map<String, dynamic>>[],
        },
      ],
    };

void main() {
  test('parses the location block, menu groups and uncategorized products', () {
    final menu = RestaurantMenuDto.fromJson(_menuJson());

    expect(menu.location.id, 'loc-1');
    expect(menu.location.canOrder, isTrue);
    expect(menu.menuGroups, hasLength(1));
    expect(menu.menuGroups.single.name, 'Burgers');
    expect(menu.uncategorized.single.name, 'Water');
  });

  test('parses a product with its image, price and option groups', () {
    final product = RestaurantMenuDto.fromJson(_menuJson()).menuGroups.single.products.single;

    expect(product.id, 'p-1');
    expect(product.description, 'Beef and cheese');
    expect(product.price.amountMinorUnits, 2500);
    expect(product.firstImageUrl, 'https://x/burger.png');
    final group = product.optionGroups.single;
    expect(group.required, isTrue);
    expect(group.minSelections, 1);
    expect(group.maxSelections, 1);
    expect(group.options.map((option) => option.name), ['Regular', 'Large']);
    expect(group.options.last.priceDelta.amountMinorUnits, 500);
  });

  test('a product without images or description has none', () {
    final product = RestaurantMenuDto.fromJson(_menuJson()).uncategorized.single;

    expect(product.description, isNull);
    expect(product.firstImageUrl, isNull);
    expect(product.optionGroups, isEmpty);
  });

  test('exposes every product across groups and uncategorized', () {
    final menu = RestaurantMenuDto.fromJson(_menuJson());

    expect(menu.allProducts.map((product) => product.id), ['p-1', 'p-2']);
  });
}
