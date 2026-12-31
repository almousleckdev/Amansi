import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/orders/presentation/formatting/average_preparation.dart';

import '../../support/test_orders.dart';

void main() {
  test('the average goes from accepted to ready, in minutes', () {
    final orders = [
      testOrder(
        'AAAA',
        status: OrderStatus.delivered,
        acceptedAgo: const Duration(minutes: 30),
        readyAgo: const Duration(minutes: 20),
      ),
      testOrder(
        'BBBB',
        status: OrderStatus.delivered,
        acceptedAgo: const Duration(minutes: 40),
        readyAgo: const Duration(minutes: 15),
      ),
    ];

    expect(averagePreparationMinutes(orders), 18);
  });

  test('without an order that was cooked there is no average', () {
    expect(averagePreparationMinutes([]), isNull);
    expect(averagePreparationMinutes([testOrder('CCCC')]), isNull);
  });
}
