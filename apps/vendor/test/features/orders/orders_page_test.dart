import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/orders/data/order_customer.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/rider_tracking/data/order_rider.dart';
import 'package:vendor_app/features/rider_tracking/presentation/order_rider_provider.dart';

import '../../support/test_orders.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  OrderRider rider(DeliveryStatus status) => OrderRider(
    deliveryId: 'd-1',
    status: status,
    restaurant: const GeoPositionDto(latitude: 12.63, longitude: -8),
    firstName: 'Seydou',
  );

  Finder badges(int count) => find.byWidgetPredicate((widget) => widget is AmansiCountBadge && widget.count == count);

  testWidgets('a new order shows its time, dishes, note and price', (tester) async {
    app.orders.orders = [testOrder('9XHB', note: 'Sans piment')];
    await app.open(tester);

    expect(find.text('13:00'), findsOneWidget);
    expect(find.text('9XHB'), findsOneWidget);
    expect(find.text('Payée il y a 2 min'), findsOneWidget);
    expect(find.text('2×'), findsOneWidget);
    expect(find.text('Riz au gras'), findsOneWidget);
    expect(find.text('Sauce à part'), findsOneWidget);
    expect(find.text('Sans piment'), findsOneWidget);
    expect(find.text('5\u202f500 FCFA'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));

  testWidgets('new orders are counted on the tab and in the bottom bar', (tester) async {
    app.orders.orders = [testOrder('NEW1'), testOrder('NEW2'), testOrder('K7PD', status: OrderStatus.preparing)];
    await app.open(tester);

    expect(badges(2), findsNWidgets(2));
    expect(find.text('En cuisine 1'), findsOneWidget);
    expect(find.text('Prêtes 0'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));

  testWidgets('the kitchen shows what is late and who is in a hurry', (tester) async {
    app.orders.orders = [
      testOrder('W3FN', status: OrderStatus.preparing, acceptedAgo: const Duration(minutes: 23)),
      testOrder('K7PD', status: OrderStatus.accepted, expediteRequested: true),
    ];
    await app.open(tester);
    await openTab(tester, 'En cuisine 2');

    expect(find.text('+3'), findsOneWidget);
    expect(find.text('Prévue à 11:57'), findsOneWidget);
    expect(find.text('En retard'), findsOneWidget);
    expect(find.text('Acceptée, pas commencée'), findsOneWidget);
    expect(find.text('Client pressé'), findsOneWidget);
  });

  testWidgets('the ready tab shows the customer, the dishes to hand over and what was delivered today', (tester) async {
    app.orders.orders = [
      testOrder(
        'H8YE',
        status: OrderStatus.readyForPickup,
        customer: const OrderCustomer(name: 'Aminata Diallo'),
      ),
      testOrder(
        'T6QA',
        status: OrderStatus.delivered,
        customer: const OrderCustomer(name: 'Moussa Keïta'),
        acceptedAgo: const Duration(minutes: 40),
        readyAgo: const Duration(minutes: 22),
        deliveredAt: noon.subtract(const Duration(minutes: 10)),
      ),
      testOrder('OLD1', status: OrderStatus.delivered, deliveredAt: noon.subtract(const Duration(days: 1))),
    ];
    await app.open(tester);
    await openTab(tester, 'Prêtes 1');

    expect(find.text('Prête depuis 2 min'), findsOneWidget);
    expect(find.text('Aminata Diallo'), findsOneWidget);
    expect(find.text('3 plats'), findsOneWidget);
    expect(find.text('Riz au gras'), findsNothing);
    expect(find.text('Le livreur apparaît ici dès qu’il accepte la livraison.'), findsOneWidget);
    expect(find.text('18 min'), findsOneWidget);
    expect(find.text('Livrées aujourd\'hui'), findsOneWidget);
    expect(find.text('T6QA, Moussa Keïta'), findsOneWidget);
    expect(find.text('Livrée à 11:50'), findsOneWidget);
    expect(find.textContaining('OLD1'), findsNothing);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));

  testWidgets('a rider who waits is shown with the number to check', (tester) async {
    app.orders.orders = [testOrder('H8YE', status: OrderStatus.readyForPickup)];
    app.riders.rider = rider(DeliveryStatus.enRouteToVendor);
    await app.open(tester);
    await openTab(tester, 'Prêtes 1');
    expect(find.text('Seydou'), findsOneWidget);
    expect(find.text('En route vers vous'), findsOneWidget);
    expect(find.text('Vérifiez le numéro avec le livreur : H8YE.'), findsNothing);

    app.riders.rider = rider(DeliveryStatus.arrivedAtVendor);
    await tester.pump(orderRiderRefreshInterval);
    await tester.pumpAndSettle();
    expect(find.text('Attend dans votre restaurant'), findsOneWidget);
    expect(find.text('Vérifiez le numéro avec le livreur : H8YE.'), findsOneWidget);
  });

  testWidgets('with nothing ready, the kitchen is one tap away', (tester) async {
    app.orders.orders = [testOrder('K7PD', status: OrderStatus.preparing)];
    await app.open(tester);
    await openTab(tester, 'Prêtes 0');
    await tester.tap(find.text('1 commande est en cuisine'));
    await tester.pumpAndSettle();

    expect(find.text('K7PD'), findsOneWidget);
  });

  testWidgets('staff without access to money see no sales on the ready tab', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'fanta',
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
      permissions: {VendorPermission.orderRead, VendorPermission.orderUpdate},
    );
    app.orders.orders = [testOrder('T6QA', status: OrderStatus.delivered)];
    await app.open(tester);
    await openTab(tester, 'Prêtes 0');

    expect(find.text('livrées'), findsOneWidget);
    expect(find.text('ventes'), findsNothing);
    expect(app.money.salesPeriods, isEmpty);
  });

  testWidgets('each empty tab says what will come', (tester) async {
    await app.open(tester);
    expect(find.text('Aucune nouvelle commande'), findsOneWidget);

    await openTab(tester, 'En cuisine 0');
    expect(find.text('Rien en cuisine'), findsOneWidget);

    await openTab(tester, 'Prêtes 0');
    expect(find.text('Aucune commande prête'), findsOneWidget);
  });

  testWidgets('a new order appears by itself within five seconds', (tester) async {
    await app.open(tester);
    app.orders.orders = [testOrder('9XHB')];
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();

    expect(find.text('9XHB'), findsOneWidget);
  });

  testWidgets('nothing is asked while the app is in the background', (tester) async {
    await app.open(tester);
    final before = app.orders.lists;
    app.inForeground = false;
    await tester.pump(const Duration(seconds: 30));

    expect(app.orders.lists, before);
  });

  testWidgets('a lost connection is said above the orders', (tester) async {
    app.orders.orders = [testOrder('9XHB')];
    await app.open(tester);
    app.orders.listFailure = const ApiException(kind: ApiErrorKind.network);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();

    expect(find.textContaining('Connexion perdue'), findsOneWidget);
    expect(find.text('9XHB'), findsOneWidget);
  });

  testWidgets('a failed start can be tried again', (tester) async {
    app.orders.listFailure = const ApiException(kind: ApiErrorKind.network);
    await app.open(tester);
    expect(find.text('Impossible de se connecter. Vérifiez votre connexion internet.'), findsOneWidget);

    app.orders
      ..listFailure = null
      ..orders = [testOrder('9XHB')];
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('9XHB'), findsOneWidget);
  });

  testWidgets('a restaurant with several addresses sees which one cooks', (tester) async {
    app.orders.orders = [testOrder('AAAA'), testOrder('BBBB', locationName: 'Hippodrome')];
    await app.open(tester);

    expect(find.text('Badalabougou'), findsOneWidget);
    expect(find.text('Hippodrome'), findsOneWidget);
  });

  testWidgets('everything fits on a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app.orders.orders = [
      testOrder('9XHB', note: 'Sans piment, sans oignon et sans tomate, merci beaucoup'),
      for (var i = 0; i < 12; i++) testOrder('N0$i', paidAgo: const Duration(minutes: 1)),
      testOrder('K7PD', status: OrderStatus.preparing, expediteRequested: true, acceptedAgo: const Duration(hours: 3)),
    ];
    await app.open(tester);
    await openTab(tester, 'En cuisine 1');

    expect(tester.takeException(), isNull);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));
}
