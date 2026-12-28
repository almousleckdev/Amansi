import 'package:amansi_push/testing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/push/alert_presenter_provider.dart';
import 'package:user_app/features/orders/data/delivery_status.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/presentation/providers/order_tracking_provider.dart';
import 'package:user_app/features/orders/presentation/widgets/arrival_alert.dart';

import '../../checkout/support/fakes.dart';
import '../support/order_fakes.dart';
import '../support/order_fixtures.dart';
import '../support/orders_harness.dart';

void main() {
  late FakeAlertPresenter alerts;
  late FakeDeliveryTrackingRepository tracking;

  Future<void> open(WidgetTester tester, DeliveryStatus status) async {
    alerts = FakeAlertPresenter();
    final order = buildOrder(status: OrderStatus.readyForPickup);
    tracking = FakeDeliveryTrackingRepository()..trackings[order.id] = buildTracking(status: status);
    final harness = OrdersHarness(orders: FakeOrderRepository()..orders = [order], tracking: tracking);
    await tester.pumpWidget(
      harness.app(const ArrivalAlert(child: SizedBox()), overrides: [alertPresenterProvider.overrideWithValue(alerts)]),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> becomes(WidgetTester tester, DeliveryStatus status) async {
    tracking.trackings.updateAll((_, _) => buildTracking(status: status));
    await tester.pump(trackingFallbackRefreshInterval);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('tells the customer once that the order has arrived', (tester) async {
    await open(tester, DeliveryStatus.enRouteToCustomer);
    expect(alerts.shown, isEmpty);

    await becomes(tester, DeliveryStatus.arrivedAtCustomer);
    await becomes(tester, DeliveryStatus.arrivedAtCustomer);

    expect(alerts.shown.single.title, 'Votre commande est arrivée');
    expect(alerts.shown.single.type, 'RIDER_ARRIVED');
  });

  testWidgets('says nothing when the app opens after the rider already arrived', (tester) async {
    await open(tester, DeliveryStatus.arrivedAtCustomer);
    await becomes(tester, DeliveryStatus.arrivedAtCustomer);

    expect(alerts.shown, isEmpty);
  });
}
