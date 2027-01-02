import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/cart/presentation/screens/cart_screen.dart';
import 'package:user_app/features/orders/data/order_dto.dart';
import 'package:user_app/features/orders/data/order_review_dto.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/data/visit_to_review.dart';
import 'package:user_app/features/orders/presentation/formatting/order_placed_label.dart';
import 'package:user_app/features/orders/presentation/providers/order_history_provider.dart';
import 'package:user_app/features/orders/presentation/screens/order_tracking_screen.dart';
import 'package:user_app/features/orders/presentation/screens/orders_screen.dart';
import 'package:user_app/features/orders/presentation/widgets/order_details_dialog.dart';
import 'package:user_app/features/orders/presentation/widgets/order_history_actions.dart';
import 'package:user_app/features/payment/data/payment_status.dart';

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

    expect(find.text('Toutes'), findsOneWidget);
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

    expect(find.text('Rien à évaluer pour le moment'), findsOneWidget);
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
    expect(find.text('Rien à évaluer pour le moment'), findsOneWidget);
  });

  testWidgets('a visit is reviewed with its marks and leaves the tab', (tester) async {
    final harness = OrdersHarness();
    harness.reviews.visits.add(
      VisitToReview(id: 'visit-1', restaurantName: 'Chez Fatou', endedAt: DateTime.utc(2027, 1, 2, 20)),
    );
    await tester.pumpWidget(harness.app(const OrdersScreen(initialTab: OrdersScreen.toReviewTab)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sur place'), findsOneWidget);
    await tester.tap(find.text('Laisser un avis'));
    await tester.pumpAndSettle();
    expect(find.text('Évaluez votre visite'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.star_border).at(3));
    await tester.pump();
    await tester.tap(
      find
          .descendant(
            of: find.ancestor(of: find.text('Service'), matching: find.byType(ReviewMarkRow)),
            matching: find.byIcon(Icons.star_border),
          )
          .at(4),
    );
    await tester.pump();
    await tester.ensureVisible(find.text('Envoyer mon avis'));
    await tester.tap(find.text('Envoyer mon avis'));
    await tester.pumpAndSettle();

    final sent = harness.reviews.submitted.single;
    expect((sent.rating, sent.marks?.food, sent.marks?.service), (4, null, 5));
    expect(sent.toJson().containsKey('driverRating'), isFalse);
    expect(find.text('Rien à évaluer pour le moment'), findsOneWidget);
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

    await tester.tap(find.byKey(OrderHistoryActions.orderAgainKey));
    await tester.pumpAndSettle();

    expect(harness.cart.clearCalls, 1);
    expect(harness.cart.addCalls.single.quantity, 2);
    expect(find.byType(CartScreen), findsOneWidget);
  });

  testWidgets('renders the segmented tabs on iOS', (tester) async {
    await open(tester, [], platform: TargetPlatform.iOS);

    expect(find.text('Toutes'), findsOneWidget);
  });

  testWidgets('a history card shows when the order was placed and no food picture', (tester) async {
    final order = buildTrackedOrder(status: OrderStatus.delivered);
    await open(tester, [order]);

    expect(find.text(orderPlacedLabel(order.placedAt, 'fr')), findsOneWidget);
    expect(find.byType(AmansiAvatar), findsOneWidget);
    expect(find.byType(AmansiImageTile), findsNothing);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('a history card offers order again and details as labelled icons on $platform', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)], platform: platform);

      expect(find.byKey(OrderHistoryActions.orderAgainKey), findsOneWidget);
      expect(find.text('Commander à nouveau'), findsNothing);
      expect(tester.getSize(find.byKey(OrderHistoryActions.detailsKey)).shortestSide, greaterThanOrEqualTo(40));
      await tester.tap(find.byKey(OrderHistoryActions.detailsKey));
      await tester.pumpAndSettle();

      expect(find.byType(OrderDetailsDialog), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('tapping order again twice refills the cart only once', (tester) async {
    final harness = await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);
    harness.cart.addLatency = const Duration(milliseconds: 300);

    await tester.tap(find.byKey(OrderHistoryActions.orderAgainKey));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(find.byKey(OrderHistoryActions.orderAgainKey), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(harness.cart.addCalls, hasLength(1));
  });

  testWidgets('refreshing the history in the background keeps the review tab on screen', (tester) async {
    final harness = await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);
    await tester.tap(find.text('À évaluer'));
    await tester.pumpAndSettle();
    harness.orders.listLatency = const Duration(milliseconds: 300);

    ProviderScope.containerOf(tester.element(find.byType(OrdersScreen))).invalidate(orderHistoryProvider);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(ShimmerEffect), findsNothing);
    expect(find.text('Chez Fatou'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  });

  testWidgets('a failed background refresh keeps the orders already shown', (tester) async {
    final harness = await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);
    harness.orders.listError = const ApiException(kind: ApiErrorKind.network);

    ProviderScope.containerOf(tester.element(find.byType(OrdersScreen))).invalidate(orderHistoryProvider);
    await tester.pumpAndSettle();

    expect(find.text('Chez Fatou'), findsOneWidget);
  });

  testWidgets('pulling the review tab down asks the server for the orders again', (tester) async {
    final harness = await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);
    await tester.tap(find.text('À évaluer'));
    await tester.pumpAndSettle();
    final before = harness.orders.listCalls;

    await tester.fling(find.text('Chez Fatou'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(harness.orders.listCalls, greaterThan(before));
  });

  testWidgets('pulling down while offline keeps the orders and says why', (tester) async {
    final harness = await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);
    harness.orders.listError = const ApiException(kind: ApiErrorKind.network);

    await tester.fling(find.text('Chez Fatou'), const Offset(0, 400), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Chez Fatou'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('an expired session replaces the orders with the way to log in again', (tester) async {
    final harness = await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);
    harness.orders.listError = const ApiException(kind: ApiErrorKind.sessionExpired);

    ProviderScope.containerOf(tester.element(find.byType(OrdersScreen))).invalidate(orderHistoryProvider);
    await tester.pumpAndSettle();

    expect(find.text('Chez Fatou'), findsNothing);
    expect(find.text('Se reconnecter'), findsOneWidget);
  });
}
