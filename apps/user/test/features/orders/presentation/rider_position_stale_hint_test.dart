import 'dart:convert';

import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/data/delivery_status.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/presentation/screens/order_tracking_screen.dart';
import 'package:user_app/features/orders/presentation/widgets/rider_position_stale_hint.dart';

import '../support/order_fixtures.dart';
import '../support/orders_harness.dart';

const _hint = "La position du livreur ne se met pas à jour pour le moment.";

String _position(double latitude, String recordedAt) => jsonEncode({
  'type': 'POSITION',
  'deliveryId': 'delivery-1',
  'latitude': latitude,
  'longitude': -8.03,
  'accuracyMeters': 6,
  'recordedAt': recordedAt,
});

void main() {
  setUp(() => TestWidgetsFlutterBinding.ensureInitialized());

  var now = DateTime.utc(2026, 10, 18, 10);

  Future<OrdersHarness> open(WidgetTester tester) async {
    now = DateTime.utc(2026, 10, 18, 10);
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final harness = OrdersHarness();
    harness.orders.orders = [buildTrackedOrder(status: OrderStatus.readyForPickup)];
    harness.tracking.trackings['order-1'] = buildTracking(status: DeliveryStatus.enRouteToVendor);
    await tester.pumpWidget(
      harness.app(
        const OrderTrackingScreen(orderId: 'order-1'),
        overrides: [clockProvider.overrideWithValue(() => now)],
      ),
    );
    await tester.pumpAndSettle();
    return harness;
  }

  Future<void> flush(WidgetTester tester) async {
    for (var turn = 0; turn < 4; turn++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  Future<void> reveal(WidgetTester tester) async {
    await tester.drag(find.byType(ListView).first, const Offset(0, -1200));
    for (var turn = 0; turn < 4; turn++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('says nothing before any live position has arrived', (tester) async {
    await open(tester);
    await reveal(tester);
    now = now.add(const Duration(minutes: 2));
    await tester.pump(RiderPositionStaleHint.checkEvery);

    expect(find.text(_hint), findsNothing);
  });

  testWidgets('says nothing while positions keep arriving', (tester) async {
    final harness = await open(tester);
    await reveal(tester);
    harness.riderConnection('delivery-1').receive(_position(12.67, '2026-10-18T10:00:00Z'));
    await flush(tester);
    now = now.add(const Duration(seconds: 15));
    await tester.pump(RiderPositionStaleHint.checkEvery);

    expect(find.text(_hint), findsNothing);
  });

  testWidgets('warns once no position arrived for more than 20 seconds', (tester) async {
    final harness = await open(tester);
    await reveal(tester);
    harness.riderConnection('delivery-1').receive(_position(12.67, '2026-10-18T10:00:00Z'));
    await flush(tester);

    now = now.add(const Duration(seconds: 25));
    await tester.pump(RiderPositionStaleHint.checkEvery);

    expect(find.text(_hint), findsOneWidget);
  });

  testWidgets('the warning goes away as soon as a position arrives again', (tester) async {
    final harness = await open(tester);
    await reveal(tester);
    final socket = harness.riderConnection('delivery-1');
    socket.receive(_position(12.67, '2026-10-18T10:00:00Z'));
    await flush(tester);
    now = now.add(const Duration(seconds: 25));
    await tester.pump(RiderPositionStaleHint.checkEvery);
    expect(find.text(_hint), findsOneWidget);

    socket.receive(_position(12.68, '2026-10-18T10:00:25Z'));
    await flush(tester);
    await tester.pump(RiderPositionStaleHint.checkEvery);

    expect(find.text(_hint), findsNothing);
  });
}
