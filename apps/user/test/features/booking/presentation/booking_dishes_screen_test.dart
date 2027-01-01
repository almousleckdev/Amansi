import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/booking/application/dish_selection.dart';
import 'package:user_app/features/booking/presentation/screens/booking_dishes_screen.dart';
import 'package:user_app/features/restaurant/presentation/widgets/choose_options_dialog.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../restaurant/support/fakes.dart';

void main() {
  DishSelection? chosen;

  Future<void> open(WidgetTester tester, {DishSelection? selection}) async {
    chosen = null;
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => chosen = await Navigator.of(context).push<DishSelection>(
                MaterialPageRoute<DishSelection>(
                  builder: (_) => BookingDishesScreen(menu: buildMenu(), selection: selection ?? DishSelection()),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder action(String productId) => find.byKey(ValueKey('booking-dish-$productId'));
  final confirm = find.widgetWithText(AmansiButton, 'Ajouter à la réservation');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('several dishes are added in one visit, with the count and the total', (tester) async {
    await open(tester);
    expect(tester.widget<AmansiButton>(confirm).onPressed, isNull);

    await tap(tester, action('p-2'));
    await tap(tester, find.descendant(of: action('p-2'), matching: find.byKey(AmansiQuantityStepper.incrementKey)));
    await tap(tester, action('p-1'));
    await tap(tester, find.textContaining('Large'));
    await tap(tester, find.textContaining('Ajouter,'));

    expect(find.byType(ChooseOptionsDialog), findsNothing);
    expect(find.textContaining('3 plats'), findsOneWidget);

    await tap(tester, confirm);
    expect(chosen!.countByProduct, {'p-2': 2, 'p-1': 1});
    expect(chosen!.total?.amountMinorUnits, 3600);
  });

  testWidgets('a dish with a choice says so and cannot be added without it', (tester) async {
    await open(tester);

    expect(find.text('Choix à faire'), findsOneWidget);

    await tap(tester, action('p-1'));
    await tap(tester, find.textContaining('Ajouter,'));

    expect(find.byType(ChooseOptionsDialog), findsOneWidget);
  });

  testWidgets('the search keeps only the dishes that match', (tester) async {
    await open(tester);

    await tester.enterText(find.byType(AmansiSearchBar), 'WAT');
    await tester.pumpAndSettle();

    expect(find.text('Water'), findsOneWidget);
    expect(find.text('Cheeseburger'), findsNothing);
  });

  testWidgets('leaving without confirming changes nothing', (tester) async {
    final selection = DishSelection();
    await open(tester, selection: selection);

    await tap(tester, action('p-2'));
    await tap(tester, find.byType(AmansiBackButton));

    expect(chosen, isNull);
    expect(selection.isEmpty, isTrue);
  });
}
