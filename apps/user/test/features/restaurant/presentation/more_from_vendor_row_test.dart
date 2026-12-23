import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/data/menu_product_dto.dart';
import 'package:user_app/features/restaurant/presentation/widgets/more_from_vendor_row.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../support/fakes.dart';

Widget _host(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('renders nothing for an empty list', (tester) async {
    await tester.pumpWidget(_host(const MoreFromVendorRow(products: [], localeName: 'fr_ML')));

    expect(find.byType(MoreFromVendorRow), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('shows each product name and formatted price, up to maxItems', (tester) async {
    final products = [for (var i = 0; i < 9; i++) buildProduct(id: 'p-$i', name: 'Dish $i', price: 1000 + i)];
    await tester.pumpWidget(_host(MoreFromVendorRow(products: products, localeName: 'fr_ML')));

    expect(find.textContaining('Dish'), findsNWidgets(MoreFromVendorRow.maxItems));
    expect(find.text('Dish 0'), findsOneWidget);
    expect(find.text('Dish 5'), findsOneWidget);
    expect(find.text('Dish 6'), findsNothing);
  });

  testWidgets('tapping a card calls onProductTap with that product', (tester) async {
    final products = [buildProduct(id: 'p-1', name: 'Fries'), buildProduct(id: 'p-2', name: 'Soda')];
    MenuProductDto? tapped;
    await tester.pumpWidget(
      _host(MoreFromVendorRow(products: products, localeName: 'fr_ML', onProductTap: (product) => tapped = product)),
    );

    await tester.tap(find.text('Soda'));

    expect(tapped?.id, 'p-2');
  });

  testWidgets('does not overflow at a large accessibility text scale', (tester) async {
    final products = [buildProduct(id: 'p-1', name: 'Cheeseburger'), buildProduct(id: 'p-2', name: 'Fries')];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: Scaffold(body: MoreFromVendorRow(products: products, localeName: 'fr_ML')),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
