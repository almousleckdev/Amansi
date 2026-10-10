import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:user_app/features/home/data/category_icon.dart';

void main() {
  test('gives each known category its own food icon, whatever the case or the spaces', () {
    expect(categoryIconFor('Desserts'), LucideIcons.iceCreamCone);
    expect(categoryIconFor('  desserts '), LucideIcons.iceCreamCone);
    expect(categoryIconFor('Drinks'), LucideIcons.cupSoda);
    expect(categoryIconFor('Fast food'), LucideIcons.sandwich);
    expect(categoryIconFor('Grilled food'), LucideIcons.flame);
    expect(categoryIconFor('Breakfast'), LucideIcons.coffee);
    expect(categoryIconFor('Sandwiches'), LucideIcons.hamburger);
    expect(categoryIconFor('African cuisine'), LucideIcons.soup);
  });

  test('knows the French names too', () {
    expect(categoryIconFor('Boissons'), LucideIcons.cupSoda);
    expect(categoryIconFor('Petit-déjeuner'), LucideIcons.coffee);
    expect(categoryIconFor('Cuisine africaine'), LucideIcons.soup);
    expect(categoryIconFor('Grillades'), LucideIcons.flame);
  });

  test('uses a fork and knife for a category it does not know', () {
    expect(categoryIconFor('Something New'), LucideIcons.utensils);
  });

  test('no two of the common categories share an icon by mistake', () {
    final names = [
      'Desserts',
      'Drinks',
      'Fast food',
      'Grilled food',
      'Breakfast',
      'Sandwiches',
      'African cuisine',
      'Pizza',
      'Seafood',
    ];

    expect(names.map(categoryIconFor).toSet(), hasLength(names.length));
  });
}
