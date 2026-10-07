import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/data/order_review_dto.dart';
import 'package:user_app/features/reviews/presentation/screens/my_reviews_screen.dart';

import '../orders/support/orders_harness.dart';

void main() {
  Future<void> open(WidgetTester tester, List<OrderReviewDto> reviews) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final harness = OrdersHarness();
    for (final review in reviews) {
      harness.reviews.reviews[review.orderId] = review;
    }
    await tester.pumpWidget(harness.app(const MyReviewsScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets('invites the customer to review once there is nothing to show', (tester) async {
    await open(tester, []);

    expect(find.text("Vous n'avez encore noté aucune commande"), findsOneWidget);
  });

  testWidgets('shows the restaurant, the comment and the rider the customer rated', (tester) async {
    await open(tester, [
      OrderReviewDto(
        id: 'review-1',
        orderId: 'order-1',
        rating: 5,
        comment: 'Très bon',
        driverRating: 4,
        driverComment: 'Rapide',
        restaurantName: 'Chez Fatou',
        driverName: 'Moussa Keita',
        createdAt: DateTime.now(),
      ),
    ]);

    expect(find.text('Chez Fatou'), findsOneWidget);
    expect(find.text('Très bon'), findsOneWidget);
    expect(find.text('Moussa Keita'), findsOneWidget);
    expect(find.text('Rapide'), findsOneWidget);
  });

  testWidgets('leaves the rider section out when only the restaurant was rated', (tester) async {
    await open(tester, [
      const OrderReviewDto(id: 'review-1', orderId: 'order-1', rating: 4, restaurantName: 'Chez Fatou'),
    ]);

    expect(find.text('Livreur'), findsNothing);
  });
}
