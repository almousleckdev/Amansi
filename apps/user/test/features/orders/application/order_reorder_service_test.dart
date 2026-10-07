import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/features/orders/application/order_reorder_service.dart';

import '../../cart/support/fakes.dart';
import '../support/order_fixtures.dart';

void main() {
  test('empties the cart then adds every line with its options and quantity', () async {
    final cart = FakeCartRepository();
    final result = await OrderReorderService(cart).reorder(buildTrackedOrder());

    expect(cart.clearCalls, 1);
    expect(cart.addCalls.single.locationId, 'loc-1');
    expect(cart.addCalls.single.productId, 'p-1');
    expect(cart.addCalls.single.optionIds, ['o-1']);
    expect(cart.addCalls.single.quantity, 2);
    expect(result.added, 1);
    expect(result.isComplete, isTrue);
  });

  test('skips an item the restaurant can no longer serve and reports it', () async {
    final cart = FakeCartRepository()..addError = const ApiException(kind: ApiErrorKind.domainRuleViolated);
    final order = buildTrackedOrder(lines: [buildTrackedOrder().lines.single, buildTrackedOrder().lines.single]);

    final result = await OrderReorderService(cart).reorder(order);

    expect(result.added, 1);
    expect(result.skipped, 1);
    expect(result.isComplete, isFalse);
  });
}
