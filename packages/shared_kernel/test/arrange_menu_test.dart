import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const meals = MenuCategory(id: 'meals', name: 'Plats');
  const drinks = MenuCategory(id: 'drinks', name: 'Boissons');
  const categories = {'yassa': meals, 'tiep': meals, 'bissap': drinks};

  List<String> arrange({List<MenuShelf<String>> sections = const [], required List<String> loose}) => [
    for (final shelf in arrangeMenu(
      sections: sections,
      dishesWithoutSection: loose,
      categoryOf: (dish) => categories[dish],
    ))
      '${shelf.id} ${shelf.name} ${shelf.dishes}',
  ];

  test('dishes without a section are shown under their own category, in the order given', () {
    expect(arrange(loose: ['yassa', 'bissap', 'tiep']), ['meals Plats [yassa, tiep]', 'drinks Boissons [bissap]']);
  });

  test('the sections of the restaurant come first and empty ones are left out', () {
    const sections = [
      MenuShelf(id: 'empty', name: 'Vide', dishes: <String>[]),
      MenuShelf(id: 'star', name: 'Nos stars', dishes: ['tiep']),
    ];
    expect(arrange(sections: sections, loose: ['bissap']), ['star Nos stars [tiep]', 'drinks Boissons [bissap]']);
  });

  test('a section and a category of the same name are one', () {
    const sections = [
      MenuShelf(id: 'own', name: ' boissons', dishes: ['eau']),
    ];
    expect(arrange(sections: sections, loose: ['bissap']), ['own  boissons [eau, bissap]']);
    expect(sections.single.dishes, ['eau']);
  });

  test('a dish whose category is unknown comes last without a name', () {
    expect(arrange(loose: ['mystère', 'yassa']), ['meals Plats [yassa]', 'unnamed null [mystère]']);
  });
}
