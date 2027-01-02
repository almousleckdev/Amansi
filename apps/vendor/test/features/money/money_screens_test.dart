import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/money/data/channel_sales.dart';
import 'package:vendor_app/features/money/data/payment_status.dart';
import 'package:vendor_app/features/money/data/ranked_sales.dart';
import 'package:vendor_app/features/money/data/sales_report.dart';
import 'package:vendor_app/features/money/data/subscription_status.dart';
import 'package:vendor_app/features/money/presentation/screens/subscription_screen.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/orders/presentation/screens/order_details_screen.dart';

import '../../support/test_money.dart';
import '../../support/test_orders.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  setUp(() => app = VendorTestApp(signedIn: true)..now = DateTime.utc(2026, 12, 29, 12));

  Finder amount(int thousands, String rest) => find.textContaining(RegExp('^$thousands\\s$rest FCFA\$'));

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String tile) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 2400);
    addTearDown(tester.view.reset);
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
    await tap(tester, find.text(tile));
  }

  testWidgets('sales compare with the days before and show the best dishes', (tester) async {
    await open(tester, 'Ventes');

    expect(amount(72, '500'), findsOneWidget);
    expect(find.textContaining('+45'), findsOneWidget);
    expect(find.text('Riz au gras'), findsOneWidget);
    expect(find.text('12 vendus'), findsOneWidget);
    expect(find.text('Samedi, de 19:00 à 20:00'), findsOneWidget);
    expect(find.text('Par adresse'), findsNothing);
    expect(find.text('Livraison et sur place'), findsOneWidget);
    expect(amount(42, '500'), findsOneWidget);
    expect(find.text('7 commandes'), findsOneWidget);
    expect(find.text('Revenus'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect((app.money.salesPeriods.last.from, app.money.salesPeriods.last.to), ('2026-12-23', '2026-12-29'));

    await tap(tester, find.text('Ce mois'));
    expect(app.money.salesPeriods.last.from, '2026-12-01');
  }, variant: bothPlatforms);

  testWidgets('touching a bar tells its day', (tester) async {
    await open(tester, 'Ventes');
    final chart = tester.getRect(find.byType(AmansiBarChart));
    await tester.tapAt(Offset(chart.right - 4, chart.center.dy));
    await tester.pumpAndSettle();

    expect(find.textContaining('29 déc.'), findsWidgets);
    expect(find.textContaining('2 commandes'), findsOneWidget);
  });

  testWidgets('several addresses are compared', (tester) async {
    app.money.salesReport = testSales(
      locations: [
        RankedSales(name: 'Badala', count: 10, sales: cfa(40000)),
        RankedSales(name: 'ACI 2000', count: 8, sales: cfa(32500)),
      ],
    );
    await open(tester, 'Ventes');

    expect(find.text('Par adresse'), findsOneWidget);
    expect(find.text('ACI 2000'), findsOneWidget);
  });

  testWidgets('a period without a sale says so and compares nothing', (tester) async {
    final none = testFigures(sales: 0, orders: 0);
    app.money.salesReport = SalesReport(
      current: none,
      previous: none,
      daily: testDays([0, 0]),
      dishes: const [],
      hourly: const [],
      locations: const [],
      delivery: ChannelSales(orders: 0, sales: cfa(0)),
      table: ChannelSales(orders: 0, sales: cfa(0)),
    );
    await open(tester, 'Ventes');

    expect(find.text('0 FCFA'), findsOneWidget);
    expect(find.text('Aucune vente sur cette période'), findsOneWidget);
    expect(find.byType(AmansiBarChart), findsNothing);
    expect(find.textContaining('période précédente'), findsNothing);
  });

  testWidgets('earnings are after refunds and explained', (tester) async {
    await open(tester, 'Gains');

    expect(amount(72, '500'), findsWidgets);
    expect(amount(80, '000'), findsOneWidget);
    expect(amount(900, '000'), findsOneWidget);
    expect(find.textContaining('100'), findsWidgets);
    expect(find.text("Les versements de Naddina ne sont pas encore disponibles dans l'application."), findsOneWidget);
  }, variant: bothPlatforms);

  testWidgets('a failure can be tried again', (tester) async {
    app.money.failure = const ApiException(kind: ApiErrorKind.network);
    await open(tester, 'Gains');
    expect(find.text('Réessayer'), findsOneWidget);

    app.money.failure = null;
    await tap(tester, find.text('Réessayer'));
    expect(amount(900, '000'), findsOneWidget);
  });

  testWidgets('payments show the share of the restaurant and open their order', (tester) async {
    app.orders.orders = [testOrder('0001', status: OrderStatus.delivered)];
    app.money.payments = [testPayment('0001'), testPayment('0002', status: PaymentStatus.refundFailed)];
    await open(tester, 'Paiements');

    expect(find.text('Commande 0001'), findsOneWidget);
    expect(amount(5, '500'), findsNWidgets(2));
    expect(find.text('Remboursement en cours'), findsWidgets);
    expect(amount(13, '500'), findsOneWidget);

    await tap(tester, find.widgetWithText(AmansiFilterChip, 'Payés'));
    expect(find.text('Commande 0002'), findsNothing);
    await tap(tester, find.text('Commande 0001'));
    expect(find.byType(OrderDetailsScreen), findsOneWidget);
  }, variant: bothPlatforms);

  testWidgets('no payment is said plainly', (tester) async {
    await open(tester, 'Paiements');

    expect(find.text('Aucun paiement'), findsOneWidget);
  });

  testWidgets('the subscription tells what is due, until when, and what was paid', (tester) async {
    app.money.currentSubscription = testSubscription(status: SubscriptionStatus.grace);
    await open(tester, 'Abonnement');

    expect(amount(10, '000'), findsNWidgets(2));
    expect(find.text('À payer'), findsOneWidget);
    expect(find.textContaining('18 janvier 2027'), findsWidgets);
    expect(find.text('1 mois'), findsOneWidget);
    await tap(tester, find.text('Contacter Naddina'));
    expect(find.text('Appeler Naddina'), findsOneWidget);
  }, variant: bothPlatforms);

  testWidgets('a subscription without a payment says so', (tester) async {
    app.money.currentSubscription = testSubscription(payments: []);
    await open(tester, 'Abonnement');

    expect(find.text('À jour'), findsOneWidget);
    expect(find.text('Aucun paiement enregistré.'), findsOneWidget);
  });

  testWidgets('a suspended owner can read the subscription', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'awa',
      businessName: 'Chez Awa',
      status: BusinessStatus.suspended,
      permissions: {VendorPermission.financeRead},
    );
    app.money.currentSubscription = testSubscription(status: SubscriptionStatus.lapsed);
    await app.open(tester);
    await tap(tester, find.text("Voir l'abonnement"));

    expect(find.text('Impayé'), findsOneWidget);
  });

  testWidgets('staff find no money anywhere', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'fanta',
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
      permissions: {VendorPermission.reviewRead},
    );
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));

    for (final tile in ['Ventes', 'Gains', 'Paiements', 'Abonnement']) {
      expect(find.text(tile), findsNothing);
    }
    expect(app.money.salesPeriods, isEmpty);
  });

  testWidgets('a subscription alert opens the subscription and refreshes it', (tester) async {
    await app.open(tester);
    app.push.tapController.add(const PushTap(type: 'SUBSCRIPTION_DUE_SOON'));
    await tester.pumpAndSettle();
    expect(find.byType(SubscriptionScreen), findsOneWidget);

    final reads = app.money.subscriptionReads;
    app.push.arrivalController.add(const PushTap(type: 'SUBSCRIPTION_PAYMENT_RECORDED'));
    await tester.pumpAndSettle();
    expect(app.money.subscriptionReads, greaterThan(reads));
  });
}
