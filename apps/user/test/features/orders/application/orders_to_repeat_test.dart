import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/application/orders_to_repeat.dart';
import 'package:user_app/features/orders/data/order_status.dart';

import '../support/order_fixtures.dart';

void main() {
  test('the last delivered order of each open restaurant, three at most', () {
    final history = [
      buildTrackedOrder(id: 'cancelled', status: OrderStatus.cancelled),
      buildTrackedOrder(id: 'latest', status: OrderStatus.delivered),
      buildTrackedOrder(id: 'older', status: OrderStatus.delivered),
    ];

    expect(
      [
        for (final order in ordersToRepeat(history, {'loc-1'})) order.id,
      ],
      ['latest'],
    );
  });

  test('a restaurant that is closed or too far is not proposed', () {
    expect(ordersToRepeat([buildTrackedOrder(status: OrderStatus.delivered)], {'loc-2'}), isEmpty);
  });
}
