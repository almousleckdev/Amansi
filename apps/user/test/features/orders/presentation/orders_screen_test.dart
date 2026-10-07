import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/cart/presentation/screens/cart_screen.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/data/order_dto.dart';
import 'package:user_app/features/orders/data/order_review_dto.dart';
import 'package:user_app/features/payment/data/payment_status.dart';
import 'package:user_app/features/orders/presentation/screens/order_tracking_screen.dart';
import 'package:user_app/features/orders/presentation/screens/orders_screen.dart';

import '../support/order_fixtures.dart';
import '../support/orders_harness.dart';

void main() {
  Future<OrdersHarness> open(WidgetTester tester, List<OrderDto> orders, {TargetPlatform? platform}) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final harness = OrdersHarness();
    harness.orders.orders = orders;
    await tester.pumpWidget(harness.app(const OrdersScreen(), platform: platform));
    await tester.pumpAndSettle();
    return harness;
  }

  testWidgets('shows the three tabs and an invitation when there is no order', (tester) async {
    await open(tester, []);

    expect(find.text('Toutes les commandes'), findsOneWidget);
    expect(find.text('À évaluer'), findsOneWidget);
    expect(find.text('Remboursements'), findsOneWidget);
    expect(find.text('Aucune commande pour le moment'), findsOneWidget);
  });

  testWidgets('lists the orders with their restaurant, status, total and item count', (tester) async {
    await open(tester, [
      buildTrackedOrder(status: OrderStatus.delivered),
      buildTrackedOrder(id: 'order-2', status: OrderStatus.cancelled),
    ]);

    expect(find.text('Chez Fatou'), findsNWidgets(2));
    expect(find.text('Commande livrée'), findsOneWidget);
    expect(find.text('Commande annulée'), findsOneWidget);
    expect(find.textContaining('2 articles'), findsNWidgets(2));
  });

  testWidgets('does not list an order still waiting for payment', (tester) async {
    await open(tester, [buildTrackedOrder(status: OrderStatus.pendingPayment)]);

    expect(find.text('Aucune commande pour le moment'), findsOneWidget);
  });

  testWidgets('the review tab lists delivered orders that have no review yet', (tester) async {
    await open(tester, [
      buildTrackedOrder(status: OrderStatus.delivered),
      buildTrackedOrder(id: 'order-2', status: OrderStatus.preparing),
    ]);

    await tester.tap(find.text('À évaluer'));
    await tester.pumpAndSettle();

    expect(find.text('Laisser un avis'), findsOneWidget);
    expect(find.text('Commande livrée'), findsOneWidget);
  });

  testWidgets('the review tab is empty once the order has been reviewed', (tester) async {
    final harness = OrdersHarness();
    harness.orders.orders = [buildTrackedOrder(status: OrderStatus.delivered)];
    harness.reviews.reviews['order-1'] = const OrderReviewDto(id: 'review-1', orderId: 'order-1', rating: 5);
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(harness.app(const OrdersScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('À évaluer'));
    await tester.pumpAndSettle();

    expect(find.text('Aucune commande à évaluer'), findsOneWidget);
  });

  testWidgets('reviewing from the review tab sends the review and removes the order from the tab', (tester) async {
    final harness = await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);

    await tester.tap(find.text('À évaluer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laisser un avis'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.star_border).at(4));
    await tester.pump();
    await tester.tap(find.text('Envoyer mon avis'));
    await tester.pumpAndSettle();

    expect(harness.reviews.submitted.single.rating, 5);
    expect(find.text('Aucune commande à évaluer'), findsOneWidget);
  });

  testWidgets('the refund tab lists paid orders that were cancelled or declined with their refund status', (
    tester,
  ) async {
    final harness = OrdersHarness();
    harness.orders.orders = [
      buildTrackedOrder(id: 'order-1', status: OrderStatus.cancelled, paidAt: DateTime.utc(2026, 10, 5, 12)),
      buildTrackedOrder(id: 'order-2', status: OrderStatus.rejected, paidAt: DateTime.utc(2026, 10, 5, 12)),
      buildTrackedOrder(id: 'order-3', status: OrderStatus.cancelled),
      buildTrackedOrder(id: 'order-4', status: OrderStatus.delivered, paidAt: DateTime.utc(2026, 10, 5, 12)),
    ];
    harness.payments.statuses = [PaymentStatus.refunded];
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(harness.app(const OrdersScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Remboursements'));
    await tester.pumpAndSettle();

    expect(find.text('Chez Fatou'), findsNWidgets(2));
    expect(find.text('Remboursé'), findsNWidgets(2));
    expect(find.textContaining('Montant remboursé'), findsNWidgets(2));
  });

  testWidgets('the refund tab says so when nothing was refunded', (tester) async {
    await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);

    await tester.tap(find.text('Remboursements'));
    await tester.pumpAndSettle();

    expect(find.text('Aucun remboursement'), findsOneWidget);
  });

  testWidgets('opens the tracking screen when an order is tapped', (tester) async {
    await open(tester, [buildTrackedOrder(status: OrderStatus.preparing)]);

    await tester.tap(find.text('Chez Fatou'));
    await tester.pumpAndSettle();

    expect(find.byType(OrderTrackingScreen), findsOneWidget);
  });

  testWidgets('order again refills the cart and opens it', (tester) async {
    final harness = await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);

    await tester.tap(find.text('Commander à nouveau'));
    await tester.pumpAndSettle();

    expect(harness.cart.clearCalls, 1);
    expect(harness.cart.addCalls.single.quantity, 2);
    expect(find.byType(CartScreen), findsOneWidget);
  });

  testWidgets('renders the segmented tabs on iOS', (tester) async {
    await open(tester, [], platform: TargetPlatform.iOS);

    expect(find.text('Toutes les commandes'), findsOneWidget);
  });
}
