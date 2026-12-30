import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/orders/presentation/formatting/order_timing.dart';

import '../../support/test_orders.dart';

void main() {
  OrderTiming timing(Duration paidAgo) => OrderTiming.of(testOrder('9XHB', paidAgo: paidAgo), noon)!;

  OrderTiming cooking(Duration acceptedAgo) => OrderTiming.of(
    testOrder('K7PD', status: OrderStatus.preparing, acceptedAgo: acceptedAgo, preparationMinutes: 20),
    noon,
  )!;

  test('a new order counts down to its limit and warns for the last three minutes', () {
    final fresh = timing(const Duration(minutes: 3));
    expect(fresh.label, '12:00');
    expect(fresh.fraction, 0.8);
    expect(fresh.isAlert, isFalse);

    expect(timing(const Duration(minutes: 12)).isAlert, isTrue);
    expect(timing(const Duration(minutes: 20)).label, '00:00');
    expect(timing(const Duration(minutes: 20)).fraction, 0);
  });

  test('the kitchen counts the minutes promised when the order was accepted', () {
    final going = cooking(const Duration(minutes: 12));
    expect(going.label, '8');
    expect(going.fraction, 0.4);
    expect(going.isAlert, isFalse);
    expect(cooking(const Duration(minutes: 19, seconds: 30)).label, '1');
  });

  test('a late order shows by how much', () {
    final late = cooking(const Duration(minutes: 23));
    expect(late.label, '+3');
    expect(late.fraction, 1);
    expect(late.isAlert, isTrue);
  });

  test('a finished order has no timer', () {
    for (final status in [
      OrderStatus.readyForPickup,
      OrderStatus.delivered,
      OrderStatus.rejected,
      OrderStatus.cancelled,
    ]) {
      expect(OrderTiming.of(testOrder('H8YE', status: status), noon), isNull);
    }
  });
}
