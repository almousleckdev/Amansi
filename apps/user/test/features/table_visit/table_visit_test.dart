import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/promotions/data/dish_price_promotion_dto.dart';
import 'package:user_app/features/table_visit/data/table_dto.dart';
import 'package:user_app/features/table_visit/presentation/screens/table_menu_screen.dart';
import 'package:user_app/features/table_visit/presentation/widgets/table_welcome_dialog.dart';
import 'package:user_app/features/table_visit/presentation/table_route.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../home/support/fakes.dart';
import '../restaurant/support/fakes.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late FakeStorefrontRepository storefront;

  setUp(
    () => storefront = FakeStorefrontRepository()
      ..table = TableDto(number: 5, location: buildLocation())
      ..menu = buildMenu(),
  );

  Future<void> open(WidgetTester tester, {Size size = const Size(400, 900), double letters = 1}) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = letters;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [storefrontRepositoryProvider.overrideWithValue(storefront)],
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SizedBox.shrink(),
          onGenerateRoute: tableRouteOf,
        ),
      ),
    );
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/t/abc123');
    await tester.pumpAndSettle();
  }

  testWidgets('the customer is welcomed at the table, says how many they are and reads the menu', (tester) async {
    await open(tester);
    expect(storefront.codesAsked, ['abc123']);
    expect(find.text('Bienvenue chez Chez Fatou'), findsOneWidget);
    expect(find.text('Table 5'), findsOneWidget);
    expect(find.text('8+'), findsOneWidget);
    expect(find.byType(AmansiChoiceDialog), findsOneWidget);
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir le menu'));
    await tester.pumpAndSettle();

    expect(find.byType(TableMenuScreen), findsOneWidget);
    expect(storefront.lastMenuLocationId, 'loc-1');
    expect(find.text('Table 5, 3 personnes'), findsOneWidget);
    expect(find.text('Cheeseburger'), findsOneWidget);
    expect(find.text('Choisissez ici, puis commandez auprès du serveur.'), findsOneWidget);
    expect(find.byType(AmansiAddButton), findsNothing);
    final dish = find.ancestor(of: find.text('Cheeseburger'), matching: find.byType(Opacity));
    expect(tester.widgetList<Opacity>(dish).map((each) => each.opacity), everyElement(1));
  }, variant: phones);

  testWidgets('a code that no longer works is explained', (tester) async {
    storefront.tableError = const ApiException(kind: ApiErrorKind.accountNotFound);
    await open(tester);
    expect(find.text('Ce QR code ne marche plus'), findsOneWidget);
    expect(find.text('Voir le menu'), findsNothing);
    expect(find.byType(AmansiChoiceDialog), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    expect(find.byType(TableWelcomeDialog), findsNothing);
  }, variant: phones);

  testWidgets('a tap beside the dialog closes it', (tester) async {
    await open(tester);
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(find.byType(TableWelcomeDialog), findsNothing);
  }, variant: phones);

  testWidgets('without network the customer tries again', (tester) async {
    storefront.tableError = const ApiException(kind: ApiErrorKind.network);
    await open(tester);
    storefront.tableError = null;
    await tester.tap(find.byType(AmansiButton));
    await tester.pumpAndSettle();
    expect(find.text('Table 5'), findsOneWidget);
  });

  testWidgets('a restaurant that is closed still shows its menu', (tester) async {
    final closed = buildLocation(canOrder: false, availability: 'CLOSED');
    storefront
      ..table = TableDto(number: 5, location: closed)
      ..menu = buildMenu(location: closed);
    await open(tester);
    await tester.tap(find.text('Voir le menu'));
    await tester.pumpAndSettle();
    expect(find.text('Cheeseburger'), findsOneWidget);
  });

  testWidgets('no promotion is shown at the table', (tester) async {
    final promotion = DishPricePromotionDto(
      price: xof(2000),
      kind: DiscountKind.percentage,
      value: 20,
      until: DateTime.utc(2099),
    );
    storefront.menu = buildMenu(
      menuGroups: const [],
      uncategorized: [buildProduct(promotion: promotion)],
    );
    await open(tester);
    await tester.tap(find.text('Voir le menu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 500'.replaceAll(' ', '\u202f')), findsOneWidget);
    expect(find.textContaining('20'), findsNothing);
  });

  testWidgets('everything fits a small phone with large letters', (tester) async {
    await open(tester, size: const Size(320, 568), letters: 1.8);
    await tester.ensureVisible(find.text('8+'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('8+'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir le menu'));
    await tester.pumpAndSettle();
    expect(find.text('Table 5, 8 personnes ou plus'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: phones);
}
