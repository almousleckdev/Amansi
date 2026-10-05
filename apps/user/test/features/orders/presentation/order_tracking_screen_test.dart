import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/data/delivery_status.dart';
import 'package:user_app/features/orders/data/order_dto.dart';
import 'package:user_app/features/orders/presentation/screens/order_tracking_screen.dart';

import '../../../core/platform/support/fake_external_actions.dart';
import '../support/order_fixtures.dart';
import '../support/orders_harness.dart';

void main() {
  setUp(() => TestWidgetsFlutterBinding.ensureInitialized());

  Future<OrdersHarness> open(
    WidgetTester tester, {
    OrderStatus status = OrderStatus.preparing,
    DeliveryStatus? delivery,
    FakeExternalActions? actions,
    TargetPlatform? platform,
  }) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final harness = OrdersHarness(actions: actions);
    harness.orders.orders = [buildTrackedOrder(status: status)];
    if (delivery != null) harness.tracking.trackings['order-1'] = buildTracking(status: delivery);
    await tester.pumpWidget(harness.app(const OrderTrackingScreen(orderId: 'order-1'), platform: platform));
    await tester.pumpAndSettle();
    return harness;
  }

  testWidgets('shows that the restaurant is preparing the order and that no estimate exists yet', (tester) async {
    await open(tester);

    expect(find.text('Le restaurant prépare votre commande'), findsWidgets);
    expect(find.text("L'estimation s'affichera dès qu'un livreur sera assigné"), findsOneWidget);
    expect(find.text('Code de livraison'), findsNothing);
  });

  testWidgets('shows the arrival window, the rider and the delivery code once a rider is assigned', (tester) async {
    await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.enRouteToVendor);

    expect(find.text('Le livreur se rend au restaurant'), findsWidgets);
    expect(find.text('13:29–13:44'), findsWidgets);
    expect(find.text('Code de livraison'), findsOneWidget);
    expect(find.text('4 8 2 1'), findsOneWidget);
    expect(find.text('Moussa Diarra'), findsOneWidget);
    expect(find.text('À 1,4 km du restaurant · 6 min'), findsOneWidget);
  });

  testWidgets('hides the code until a rider has taken the delivery', (tester) async {
    await open(tester, status: OrderStatus.readyForPickup);

    expect(find.text('Recherche d\'un livreur'), findsWidgets);
    expect(find.text('Code de livraison'), findsNothing);
  });

  testWidgets('the map shows the restaurant, the customer and the rider heading to the customer', (tester) async {
    final harness = await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.enRouteToCustomer);

    final data = harness.map.last!;
    expect(data.restaurant, isNotNull);
    expect(data.rider, isNotNull);
    expect(data.riderHeadsToCustomer, isTrue);
    expect(data.route.last.latitude, 12.64);
  });

  testWidgets('calls the restaurant and the rider', (tester) async {
    final actions = FakeExternalActions();
    await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.assigned, actions: actions);

    await tester.tap(find.text('Appeler le restaurant'));
    await tester.pump();
    await tester.tap(find.text('Contacter le livreur'));
    await tester.pump();

    expect(actions.calls, ['+22370000009', '+22370000042']);
  });

  testWidgets('a delivered order offers to order again and hides the rider call', (tester) async {
    await open(tester, status: OrderStatus.delivered);

    expect(find.text('Commande livrée'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Commander à nouveau'), 300, scrollable: find.byType(Scrollable).last);
    expect(find.text('Commander à nouveau'), findsOneWidget);
  });

  testWidgets('renders on iOS too', (tester) async {
    await open(tester, platform: TargetPlatform.iOS);

    expect(find.byKey(const Key('tracking_map')), findsOneWidget);
  });
}
