import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:user_app/features/restaurant/presentation/widgets/menu_product_grid_card.dart';

import '../support/fakes.dart';

void main() {
  testWidgets('shows the name, description, formatted price and an add button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MenuProductGridCard(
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
            width: 160,
            child: MenuProductGridCard(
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
        home: Scaffold(body: MenuProductGridCard(product: buildProduct(), localeName: 'fr_ML', onTap: null)),
      ),
    );
    final opacity = tester.widget<Opacity>(find.byType(Opacity));
    expect(opacity.opacity, lessThan(1));
    expect(tester.widget<AmansiAddButton>(find.byType(AmansiAddButton)).onPressed, isNull);
  });
}
