import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/data/delivery_status.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/data/order_dto.dart';
import 'package:user_app/features/orders/presentation/screens/order_tracking_screen.dart';
import 'package:user_app/features/orders/presentation/widgets/active_order_banner.dart';

import '../support/arrival_clock.dart';
import '../support/order_fixtures.dart';
import '../support/orders_harness.dart';

void main() {
  Future<OrdersHarness> pump(WidgetTester tester, List<OrderDto> orders, {DeliveryStatus? delivery}) async {
    final harness = OrdersHarness();
    harness.orders.orders = orders;
    if (delivery != null) harness.tracking.trackings['order-1'] = buildTracking(status: delivery);
    await tester.pumpWidget(
      harness.app(
        const Scaffold(
          body: Align(alignment: Alignment.bottomRight, child: ActiveOrderBanner()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return harness;
  }

  testWidgets('shows the restaurant step and the arrival window of the ongoing order', (tester) async {
    await pump(tester, [
      buildTrackedOrder(status: OrderStatus.readyForPickup),
    ], delivery: DeliveryStatus.enRouteToCustomer);

    expect(find.text('Livraison en cours'), findsOneWidget);
    expect(find.text('Arrivée ${arrivalClock(12, 29)} – ${arrivalClock(12, 44)}'), findsOneWidget);
  });

  testWidgets('falls back to the restaurant name while there is no estimate', (tester) async {
    await pump(tester, [buildTrackedOrder(status: OrderStatus.preparing)]);

    expect(find.text('Commande en préparation'), findsOneWidget);
    expect(find.text('Chez Fatou'), findsOneWidget);
  });

  testWidgets('stays hidden until the restaurant has accepted the order', (tester) async {
    await pump(tester, [buildTrackedOrder(status: OrderStatus.placed)]);

    expect(find.text('Chez Fatou'), findsNothing);
    expect(find.text('En attente du restaurant'), findsNothing);
  });

  testWidgets('shows nothing when no order is ongoing', (tester) async {
    await pump(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);

    expect(find.byType(ActiveOrderBanner), findsOneWidget);
    expect(find.text('Chez Fatou'), findsNothing);
  });

  testWidgets('opens the tracking screen when tapped', (tester) async {
    await pump(tester, [buildTrackedOrder(status: OrderStatus.preparing)]);

    await tester.tap(find.text('Commande en préparation'));
    await tester.pumpAndSettle();

    expect(find.byType(OrderTrackingScreen), findsOneWidget);
  });
}
