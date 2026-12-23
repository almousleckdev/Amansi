import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/data/menu_product_dto.dart';
import 'package:user_app/features/restaurant/presentation/widgets/menu_product_grid_card.dart';
import 'package:user_app/features/restaurant/presentation/widgets/menu_section.dart';
import 'package:user_app/features/restaurant/presentation/widgets/menu_section_block.dart';

import '../support/fakes.dart';

void main() {
  testWidgets('renders one grid card per product in a 2-column grid', (tester) async {
    final section = MenuSection(id: 's-1', title: 'Burgers', products: [buildProduct(id: 'p-1'), buildProduct(id: 'p-2')]);
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: MenuSectionBlock(section: section, localeName: 'fr_ML', onProductTap: (_) {}))),
    );
    expect(find.byType(MenuProductGridCard), findsNWidgets(2));
    expect(find.byType(GridView), findsOneWidget);
    final grid = tester.widget<GridView>(find.byType(GridView));
    expect((grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount).crossAxisCount, 2);
  });

  testWidgets('tapping a card calls onProductTap with that product', (tester) async {
    final product = buildProduct(id: 'p-1');
    final section = MenuSection(id: 's-1', title: 'Burgers', products: [product]);
    MenuProductDto? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: MenuSectionBlock(section: section, localeName: 'fr_ML', onProductTap: (p) => tapped = p)),
      ),
    );
    await tester.tap(find.byType(MenuProductGridCard));
    expect(tapped?.id, 'p-1');
  });

  testWidgets('does not overflow at a large accessibility text scale', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final section = MenuSection(
      id: 's-1',
      title: 'Burgers',
      products: [buildProduct(id: 'p-1'), buildProduct(id: 'p-2')],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: const Size(320, 800), textScaler: const TextScaler.linear(1.5)),
          child: Scaffold(body: MenuSectionBlock(section: section, localeName: 'fr_ML', onProductTap: (_) {})),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
