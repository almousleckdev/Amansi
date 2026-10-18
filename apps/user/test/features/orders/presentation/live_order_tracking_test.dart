import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/data/delivery_status.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/presentation/providers/order_tracking_provider.dart';
import 'package:user_app/features/orders/presentation/screens/order_tracking_screen.dart';

import '../support/order_fixtures.dart';
import '../support/orders_harness.dart';

String position(double latitude, double longitude, String recordedAt, {String deliveryId = 'delivery-1'}) =>
    jsonEncode({
      'type': 'POSITION',
      'deliveryId': deliveryId,
      'latitude': latitude,
      'longitude': longitude,
      'accuracyMeters': 6,
      'recordedAt': recordedAt,
    });

void main() {
  setUp(() => TestWidgetsFlutterBinding.ensureInitialized());

  Future<void> flush(WidgetTester tester) async {
    for (var turn = 0; turn < 4; turn++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  Future<OrdersHarness> open(
    WidgetTester tester, {
    OrderStatus status = OrderStatus.readyForPickup,
    DeliveryStatus? delivery = DeliveryStatus.enRouteToVendor,
  }) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final harness = OrdersHarness();
    harness.orders.orders = [buildTrackedOrder(status: status)];
    if (delivery != null) harness.tracking.trackings['order-1'] = buildTracking(status: delivery);
    await tester.pumpWidget(harness.app(const OrderTrackingScreen(orderId: 'order-1')));
    await tester.pumpAndSettle();
    return harness;
  }

  testWidgets('the rider moves on the map the moment a position arrives, without asking the server again', (
    tester,
  ) async {
    final harness = await open(tester);
    final fetchesBefore = harness.tracking.fetches;
    expect(harness.map.last!.rider!.latitude, 12.66);

    harness.riderConnection('delivery-1').receive(position(12.67, -8.03, '2026-10-18T10:00:04Z'));
    await flush(tester);

    expect(harness.map.last!.rider!.latitude, 12.67);
    expect(harness.map.last!.rider!.longitude, -8.03);
    expect(harness.tracking.fetches, fetchesBefore);
  });

  testWidgets('each new position moves the rider again', (tester) async {
    final harness = await open(tester);
    final socket = harness.riderConnection('delivery-1');

    socket.receive(position(12.67, -8.03, '2026-10-18T10:00:04Z'));
    await flush(tester);
    socket.receive(position(12.68, -8.04, '2026-10-18T10:00:08Z'));
    await flush(tester);

    expect(harness.map.last!.rider!.latitude, 12.68);
  });

  testWidgets('a late position never moves the rider backwards', (tester) async {
    final harness = await open(tester);
    final socket = harness.riderConnection('delivery-1');
    socket.receive(position(12.68, -8.04, '2026-10-18T10:00:08Z'));
    await flush(tester);

    socket.receive(position(12.67, -8.03, '2026-10-18T10:00:04Z'));
    await flush(tester);

    expect(harness.map.last!.rider!.latitude, 12.68);
  });

  testWidgets('a position of another delivery is ignored', (tester) async {
    final harness = await open(tester);

    harness.riderConnection('delivery-1').receive(position(12.9, -8.9, '2026-10-18T10:00:04Z', deliveryId: 'other'));
    await flush(tester);

    expect(harness.map.last!.rider!.latitude, 12.66);
  });

  testWidgets('no connection is opened while no rider has been assigned', (tester) async {
    final harness = await open(tester, status: OrderStatus.preparing, delivery: null);

    expect(harness.riderConnections, isEmpty);
  });

  testWidgets('the connection is opened for the delivery and closed when the screen goes away', (tester) async {
    final harness = await open(tester);
    final socket = harness.riderConnection('delivery-1');
    expect(socket.starts, 1);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    expect(socket.stops, greaterThanOrEqualTo(1));
  });

  testWidgets('while the live connection is down the server is asked every few seconds', (tester) async {
    final harness = await open(tester);
    final before = harness.tracking.fetches;

    await tester.pump(trackingFallbackRefreshInterval);
    await tester.pump();
    await tester.pump(trackingFallbackRefreshInterval);
    await tester.pump();

    expect(harness.tracking.fetches, greaterThanOrEqualTo(before + 2));
  });

  testWidgets('while the live connection is up the server is asked far less often', (tester) async {
    final harness = await open(tester);
    harness.riderConnection('delivery-1').setConnected(true);
    await flush(tester);
    await tester.pump(trackingFallbackRefreshInterval);
    await tester.pump();
    final before = harness.tracking.fetches;

    await tester.pump(trackingFallbackRefreshInterval * 2);
    await tester.pump();
    expect(harness.tracking.fetches, before);

    await tester.pump(trackingLiveRefreshInterval);
    await tester.pump();
    expect(harness.tracking.fetches, greaterThan(before));
  });

  testWidgets('a new step of the delivery refreshes the screen at once', (tester) async {
    final harness = await open(tester);
    harness.riderConnection('delivery-1').setConnected(true);
    await flush(tester);
    final before = harness.tracking.fetches;
    harness.tracking.trackings['order-1'] = buildTracking(status: DeliveryStatus.arrivedAtVendor);

    harness
        .riderConnection('delivery-1')
        .receive(jsonEncode({'type': 'STATUS', 'deliveryId': 'delivery-1', 'status': 'ARRIVED_AT_VENDOR'}));
    await flush(tester);

    expect(harness.tracking.fetches, greaterThan(before));
    expect(find.text('Le livreur est au restaurant'), findsWidgets);
  });

  testWidgets('the end of the delivery refreshes the screen at once', (tester) async {
    final harness = await open(tester);
    harness.riderConnection('delivery-1').setConnected(true);
    await flush(tester);
    final before = harness.tracking.fetches;

    harness
        .riderConnection('delivery-1')
        .receive(jsonEncode({'type': 'ENDED', 'deliveryId': 'delivery-1', 'reason': 'DELIVERED'}));
    await flush(tester);

    expect(harness.tracking.fetches, greaterThan(before));
  });
}
