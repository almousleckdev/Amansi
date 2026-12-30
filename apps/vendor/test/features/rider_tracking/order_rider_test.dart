import 'dart:convert';

import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/rider_tracking/data/order_rider.dart';
import 'package:vendor_app/features/rider_tracking/presentation/order_rider_provider.dart';

import '../../support/test_orders.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const restaurant = GeoPositionDto(latitude: 12.63, longitude: -8.0);

  OrderRider rider(DeliveryStatus status) => OrderRider(
    deliveryId: 'd-1',
    status: status,
    restaurant: restaurant,
    firstName: 'Moussa',
    position: const GeoPositionDto(latitude: 12.64, longitude: -8.01),
  );

  setUp(() {
    app = VendorTestApp(signedIn: true);
    app.orders.orders = [testOrder('9XHB', status: OrderStatus.readyForPickup)];
  });

  Future<void> openOrder(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await app.open(tester);
    await tester.tap(find.text('Prêtes 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('9XHB'));
    await tester.pumpAndSettle();
  }

  Future<void> receive(WidgetTester tester, Map<String, Object> event) async {
    app.riderConnection.receive(jsonEncode({'deliveryId': 'd-1', ...event}));
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets('a ready order shows who is coming and moves them live', (tester) async {
    app.riders.rider = rider(DeliveryStatus.enRouteToVendor);
    await openOrder(tester);

    expect(find.text('Moussa'), findsOneWidget);
    expect(find.text('En route vers vous'), findsOneWidget);
    expect(app.riderMap!.customer, isNull);
    expect(app.riderMap!.restaurant, restaurant);
    expect(app.riderMap!.rider!.latitude, 12.64);

    await receive(tester, {
      'type': 'POSITION',
      'latitude': 12.635,
      'longitude': -8.0,
      'accuracyMeters': 5,
      'recordedAt': '2026-12-29T12:00:04Z',
    });
    expect(app.riderMap!.rider!.latitude, 12.635);

    app.riders.rider = rider(DeliveryStatus.arrivedAtVendor);
    await receive(tester, {'type': 'STATUS', 'status': 'ARRIVED_AT_VENDOR'});
    expect(find.text('Attend dans votre restaurant'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));

  testWidgets('without a rider it says so, then the rider appears', (tester) async {
    await openOrder(tester);
    expect(find.text('Le livreur apparaît ici dès qu’il accepte la livraison.'), findsOneWidget);

    app.riders.rider = rider(DeliveryStatus.assigned);
    await tester.pump(orderRiderRefreshInterval);
    await tester.pumpAndSettle();
    expect(find.text('Moussa'), findsOneWidget);
  });

  testWidgets('the map closes when the delivery ends', (tester) async {
    app.riders.rider = rider(DeliveryStatus.arrivedAtCustomer);
    await openOrder(tester);
    expect(find.text('Arrivé chez le client'), findsOneWidget);

    app.orders.orders = [testOrder('9XHB', status: OrderStatus.delivered)];
    app.riders.rider = null;
    await receive(tester, {'type': 'ENDED', 'reason': 'DELIVERED'});

    expect(find.text('Moussa'), findsNothing);
    expect(find.text('Livrée'), findsWidgets);
  });

  testWidgets('a lost connection is explained and tried again', (tester) async {
    app.riders.failure = const ApiException(kind: ApiErrorKind.network);
    await openOrder(tester);
    expect(find.text('Impossible d’afficher le livreur pour le moment.'), findsOneWidget);

    app.riders
      ..failure = null
      ..rider = rider(DeliveryStatus.assigned);
    await tester.pump(orderRiderRefreshInterval);
    await tester.pumpAndSettle();
    expect(find.text('Moussa'), findsOneWidget);
  });

  testWidgets('an order still in the kitchen asks for no rider', (tester) async {
    app.orders.orders = [testOrder('9XHB', status: OrderStatus.preparing)];
    await app.open(tester);
    await tester.tap(find.text('En cuisine 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('9XHB'));
    await tester.pumpAndSettle();

    expect(app.riders.lookups, 0);
  });
}
