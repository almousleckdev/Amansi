import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/core/widgets/action_button.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/bookings/presentation/screens/dining_tables_screen.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/orders/presentation/screens/order_history_screen.dart';
import 'package:vendor_app/features/restaurant/data/location_status.dart';

import '../../support/test_money.dart';
import '../../support/test_orders.dart' show testOrder;
import '../../support/test_location.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  setUp(() => app = VendorTestApp(signedIn: true)..now = DateTime.utc(2026, 12, 29, 12));

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
  }

  Finder action(String label) => find.widgetWithText(ActionButton, label);

  testWidgets('shows today in Mali time, the state and the closing time', (tester) async {
    await open(tester);

    expect((app.money.salesPeriods.first.from, app.money.salesPeriods.first.to), ('2026-12-29', '2026-12-29'));
    expect(find.textContaining('500 FCFA'), findsOneWidget);
    expect(find.text('18'), findsOneWidget);
    expect(find.text('4,6'), findsOneWidget);
    expect(find.text('Ouvert aux commandes'), findsOneWidget);
    expect(find.text('Fermeture à 22:00'), findsOneWidget);
  }, variant: bothPlatforms);

  testWidgets('a day without an order shows zero sales and no average', (tester) async {
    app.money.salesReport = testSales(current: testFigures(sales: 0, orders: 0));
    app.reviews.rating = const RatingSummaryDto(average: 0, count: 0);
    await open(tester);

    expect(find.text('0 FCFA'), findsOneWidget);
    expect(find.text('–'), findsNWidgets(2));
  });

  testWidgets('missing figures say so, can be tried again and hide nothing else', (tester) async {
    app.money.failure = const ApiException(kind: ApiErrorKind.network);
    await open(tester);
    expect(find.text('Ouvert aux commandes'), findsOneWidget);

    app.money.failure = null;
    await tap(tester, find.text('Chiffres indisponibles. Touchez pour réessayer.'));
    expect(find.textContaining('500 FCFA'), findsOneWidget);
  });

  testWidgets('open but outside the opening hours is said plainly', (tester) async {
    app.now = DateTime.utc(2026, 12, 29, 23);
    await open(tester);

    expect(find.text("Hors des horaires d'ouverture"), findsOneWidget);
    expect(find.text('Ouvre mercredi à 08:00'), findsOneWidget);
  });

  testWidgets('pausing warns about the orders in the kitchen, then the restaurant resumes', (tester) async {
    app.orders.orders = [
      testOrder('0001', status: OrderStatus.accepted),
      testOrder('0002', status: OrderStatus.preparing),
      testOrder('0003', status: OrderStatus.preparing, locationName: 'ACI 2000'),
    ];
    await open(tester);
    await tap(tester, find.text('Changer'));
    expect(tester.widget<ActionButton>(action('Ouvrir')).onPressed, isNull);

    await tap(tester, find.text('En pause'));
    expect(find.text('Vos 2 commandes en cuisine continuent. Terminez-les normalement.'), findsOneWidget);
    await tap(tester, action('Mettre en pause'));
    expect(app.locations.changes, ['paused badalabougou']);
    expect(find.text('En pause'), findsOneWidget);

    await tap(tester, find.text('Commandes'));
    expect(find.widgetWithText(AmansiOnlinePill, 'En pause'), findsOneWidget);

    await tap(tester, find.text('Restaurant'));
    await tap(tester, find.text('Changer'));
    await tap(tester, find.text('Ouvert aux commandes'));
    await tap(tester, action('Ouvrir'));
    expect(app.locations.changes, ['paused badalabougou', 'open badalabougou']);
  }, variant: bothPlatforms);

  testWidgets('a closed restaurant is offered opening, not a pause', (tester) async {
    app.locations.locations = [testLocation(id: 'b', name: 'Badala', status: LocationStatus.closed)];
    await open(tester);
    await tap(tester, find.text('Changer'));

    expect(find.text('En pause'), findsNothing);
    expect(find.text('Ouvert aux commandes'), findsOneWidget);
  });

  testWidgets('the chosen location is the one that changes', (tester) async {
    app.locations.locations = [
      testLocation(id: 'badala', name: 'Badala', status: LocationStatus.open),
      testLocation(id: 'aci', name: 'ACI 2000', status: LocationStatus.open),
    ];
    await open(tester);
    await tap(tester, find.text('Badala'));
    await tap(tester, find.text('ACI 2000'));
    await tap(tester, find.text('Changer'));
    expect(find.text('Pour ACI 2000 seulement.'), findsOneWidget);
    await tap(tester, find.text('Fermé aux commandes'));
    await tap(tester, action('Fermer aux commandes'));

    expect(app.locations.changes, ['closed aci']);
  }, variant: bothPlatforms);

  testWidgets('the tables and their QR codes are one tap away', (tester) async {
    await open(tester);
    await tap(tester, find.text('Tables et QR codes'));

    expect(find.byType(DiningTablesScreen), findsOneWidget);
    expect(find.text('Imprimer les QR codes'), findsOneWidget);
  }, variant: bothPlatforms);

  testWidgets('the past orders are one tap away', (tester) async {
    await open(tester);
    await tap(tester, find.text('Historique des commandes'));

    expect(find.byType(OrderHistoryScreen), findsOneWidget);
  });

  testWidgets('every label stays whole on a small phone with large letters', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester);
    await tester.drag(find.byType(AmansiRefreshableList), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('staff see the state, and neither figures nor settings', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'fanta',
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
      permissions: {VendorPermission.orderUpdate, VendorPermission.menuAvailability, VendorPermission.reviewRead},
    );
    await open(tester);

    expect(find.text('Ouvert aux commandes'), findsOneWidget);
    expect(find.text('Changer'), findsNothing);
    expect(find.text('Ventes du jour'), findsNothing);
    for (final setting in [
      'Profil',
      'Horaires',
      'Équipe',
      'Réservations',
      'Adresses',
      'Livraisons',
      'Tables et QR codes',
    ]) {
      expect(find.text(setting), findsNothing);
    }
    expect(find.text('Avis'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Réglages'),
      100,
      scrollable: find.descendant(of: find.byType(AmansiRefreshableList), matching: find.byType(Scrollable)).first,
    );
    expect(find.text('Réglages'), findsOneWidget);
    expect(app.money.salesPeriods, isEmpty);
  });

  testWidgets('signing out from the restaurant asks first', (tester) async {
    await open(tester);
    await tap(tester, find.byType(SignOutIconButton));
    await tap(tester, find.text('Annuler'));
    expect(app.tokens.accessToken, isNotNull);

    await tap(tester, find.byType(SignOutIconButton));
    await tap(tester, find.text('Se déconnecter').last);
    expect(find.text('Restaurant'), findsNothing);
  }, variant: bothPlatforms);
}
