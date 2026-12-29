import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/data/menu_product_dto.dart';
import 'package:user_app/features/restaurant/presentation/widgets/menu_product_tile.dart';
import 'package:user_app/features/restaurant/presentation/widgets/menu_section.dart';
import 'package:user_app/features/restaurant/presentation/widgets/menu_section_block.dart';

import '../support/fakes.dart';

void main() {
  testWidgets('renders one full-width row per product, in order', (tester) async {
    final section = MenuSection(
      id: 's-1',
      title: 'Burgers',
      products: [
        buildProduct(id: 'p-1'),
        buildProduct(id: 'p-2'),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MenuSectionBlock(section: section, localeName: 'fr_ML', onProductTap: (_) {}),
        ),
      ),
    );
    expect(find.byType(MenuProductTile), findsNWidgets(2));
    final first = tester.getRect(find.byType(MenuProductTile).first);
    final second = tester.getRect(find.byType(MenuProductTile).last);
    expect(second.top, greaterThan(first.bottom));
    expect(second.width, first.width);
  });

  testWidgets('tapping a card calls onProductTap with that product', (tester) async {
    final product = buildProduct(id: 'p-1');
    final section = MenuSection(id: 's-1', title: 'Burgers', products: [product]);
    MenuProductDto? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MenuSectionBlock(section: section, localeName: 'fr_ML', onProductTap: (p) => tapped = p),
        ),
      ),
    );
    await tester.tap(find.byType(MenuProductTile));
    expect(tapped?.id, 'p-1');
  });

  testWidgets('does not overflow at a large accessibility text scale', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final section = MenuSection(
      id: 's-1',
      title: 'Burgers',
      products: [
        buildProduct(id: 'p-1'),
        buildProduct(id: 'p-2'),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: const Size(320, 800), textScaler: const TextScaler.linear(1.5)),
          child: Scaffold(
            body: MenuSectionBlock(section: section, localeName: 'fr_ML', onProductTap: (_) {}),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
