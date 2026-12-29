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
    final opacity = tester.widget<Opacity>(find.byType(Opacity));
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

  testWidgets('a dish in the cart has the brand outline', (tester) async {
    Future<Color> outline({required bool inCart}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MenuProductTile(product: buildProduct(), localeName: 'fr', onTap: () {}, inCart: inCart),
          ),
        ),
      );
      final card = tester.widget<Container>(
        find.descendant(of: find.byType(AmansiTappable), matching: find.byType(Container)).first,
      );
      return ((card.decoration! as BoxDecoration).border! as Border).top.color;
    }

    expect(await outline(inCart: true), AmansiColors.primary);
    expect(await outline(inCart: false), AmansiColors.shimmerBase);
  });

  testWidgets('the price is beside the button, and above the quantity when there is no room', (tester) async {
    Future<(Rect, Rect)> priceAndAction(Widget action, {required double width}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: width,
              child: MenuProductTile(product: buildProduct(), localeName: 'fr', onTap: () {}, action: action),
            ),
          ),
        ),
      );
      return (tester.getRect(find.textContaining('500 FCFA')), tester.getRect(find.byWidget(action)));
    }

    final (price, button) = await priceAndAction(const AmansiAddButton(onPressed: null, diameter: 32), width: 360);
    expect(price.right, lessThanOrEqualTo(button.left));
    expect(price.center.dy, inInclusiveRange(button.top, button.bottom));

    final (raised, quantity) = await priceAndAction(
      AmansiQuantityStepper(compact: true, quantity: 1, onIncrement: () {}, onDecrement: () {}),
      width: 260,
    );
    expect(raised.bottom, lessThanOrEqualTo(quantity.top));
  });
}
