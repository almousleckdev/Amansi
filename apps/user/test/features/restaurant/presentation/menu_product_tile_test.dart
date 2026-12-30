import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:user_app/features/restaurant/presentation/widgets/menu_product_tile.dart';

import '../support/fakes.dart';

void main() {
  testWidgets('shows the name, description, formatted price and an add button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MenuProductTile(
            product: buildProduct(name: 'Pepperoni Pizza', price: 7500),
            localeName: 'fr_ML',
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.text('Pepperoni Pizza'), findsOneWidget);
    expect(find.textContaining('7'), findsOneWidget);
    expect(find.byType(AmansiAddButton), findsOneWidget);
  });

  testWidgets('decodes the image at the card width instead of its full resolution', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 260,
            child: MenuProductTile(
              product: buildProduct(images: const ['https://img.test/1.png']),
              localeName: 'fr_ML',
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    final provider = image.image;
    expect(provider, isA<ResizeImage>());
    expect((provider as ResizeImage).width, lessThan(800));
  });

  testWidgets('is dimmed and the add button is disabled when onTap is null', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MenuProductTile(product: buildProduct(), localeName: 'fr_ML', onTap: null),
        ),
      ),
    );
    final opacity = tester.widget<Opacity>(
      find.ancestor(of: find.byType(AmansiDishTile), matching: find.byType(Opacity)),
    );
    expect(opacity.opacity, lessThan(1));
    expect(tester.widget<AmansiAddButton>(find.byType(AmansiAddButton)).onPressed, isNull);
  });

  testWidgets('a narrow phone and large text keep the price and the action readable', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(1.5)),
          child: Scaffold(
            body: SizedBox(
              width: 210,
              child: MenuProductTile(
                product: buildProduct(name: 'Poulet braise aux oignons et au citron', price: 12500),
                localeName: 'fr',
                onTap: () {},
                action: AmansiQuantityStepper(compact: true, quantity: 12, onIncrement: () {}, onDecrement: () {}),
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.textContaining('500 FCFA'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('a dish is a plain row without a card border', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MenuProductTile(product: buildProduct(), localeName: 'fr', onTap: () {}),
        ),
      ),
    );

    final bordered = tester
        .widgetList<Container>(find.descendant(of: find.byType(MenuProductTile), matching: find.byType(Container)))
        .where((box) => box.decoration is BoxDecoration && (box.decoration! as BoxDecoration).border != null);
    expect(bordered, isEmpty);
    expect(tester.getSize(find.byType(AmansiImageTile)).width, greaterThanOrEqualTo(96));
  });

  testWidgets('the name of a dish in the cart is highlighted', (tester) async {
    Future<Color?> nameColor({required bool inCart}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MenuProductTile(product: buildProduct(), localeName: 'fr', onTap: () {}, inCart: inCart),
          ),
        ),
      );
      return tester.widget<Text>(find.text('Cheeseburger')).style!.color;
    }

    expect(await nameColor(inCart: true), AmansiColors.messageWarning);
    expect(await nameColor(inCart: false), AmansiColors.textPrimary);
  });

  testWidgets('the price is on the same line as the quantity on a normal phone', (tester) async {
    final stepper = AmansiQuantityStepper(
      compact: true,
      accent: true,
      quantity: 1,
      onIncrement: () {},
      onDecrement: () {},
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: MenuProductTile(product: buildProduct(), localeName: 'fr', onTap: () {}, action: stepper),
          ),
        ),
      ),
    );

    final price = tester.getRect(find.textContaining('500 FCFA'));
    final quantity = tester.getRect(find.byWidget(stepper));
    expect(price.right, lessThanOrEqualTo(quantity.left));
    expect(price.center.dy, inInclusiveRange(quantity.top, quantity.bottom));
  });
}
