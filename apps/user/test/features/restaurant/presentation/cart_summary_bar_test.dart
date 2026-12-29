import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/cart/data/cart_dto.dart';
import 'package:user_app/features/restaurant/presentation/widgets/cart_summary_bar.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../cart/support/fakes.dart';

Future<void> _pump(WidgetTester tester, {String? otherRestaurantName, double textScale = 1}) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        bottomNavigationBar: CartSummaryBar(cart: _cart, otherRestaurantName: otherRestaurantName),
      ),
    ),
  );
}

final CartDto _cart = buildCart(lines: [buildLine(quantity: 3)]);

void main() {
  testWidgets('shows the number of dishes, the total and a yellow button', (tester) async {
    await _pump(tester);

    expect(tester.widget<AmansiCountBadge>(find.byType(AmansiCountBadge)).count, 3);
    expect(find.text(_cart.subtotal.format('fr')), findsOneWidget);
    final button = tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Voir le panier'));
    expect(button.backgroundColor, AmansiColors.accent);
    expect(button.foregroundColor, AmansiColors.textPrimary);
  });

  testWidgets('names the other restaurant and fits a small phone with large text', (tester) async {
    await _pump(tester, otherRestaurantName: 'Restaurant Chez Bakary de Badalabougou', textScale: 1.5);

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Restaurant Chez Bakary'), findsOneWidget);
  });
}
