import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/cart/presentation/screens/cart_screen.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/presentation/providers/favourite_orders_provider.dart';
import 'package:user_app/features/orders/presentation/widgets/order_again_row.dart';

import '../../cart/support/fakes.dart';
import '../support/order_fixtures.dart';
import '../support/orders_harness.dart';

void main() {
  Future<OrdersHarness> open(WidgetTester tester, {required bool fullBasket}) async {
    final harness = OrdersHarness();
    if (fullBasket) harness.cart.cart = buildCart(lines: [buildLine(quantity: 1)]);
    await tester.pumpWidget(
      harness.app(
        const Scaffold(body: OrderAgainRow()),
        overrides: [
          favouriteOrdersProvider.overrideWith((ref) async => [buildTrackedOrder(status: OrderStatus.delivered)]),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chez Fatou'));
    await tester.pumpAndSettle();
    return harness;
  }

  testWidgets('the home page shows a past order and puts it in the basket', (tester) async {
    final harness = await open(tester, fullBasket: false);

    expect(harness.cart.addCalls.single.quantity, 2);
    expect(find.byType(CartScreen), findsOneWidget);
  });

  testWidgets('a basket with dishes is replaced only after a yes', (tester) async {
    final harness = await open(tester, fullBasket: true);
    expect(find.text('Remplacer votre panier ?'), findsOneWidget);
    expect(harness.cart.clearCalls, 0);

    await tester.tap(find.text('Remplacer'));
    await tester.pumpAndSettle();

    expect((harness.cart.clearCalls, harness.cart.addCalls.length), (1, 1));
  });

  testWidgets('a basket is kept when the customer says no', (tester) async {
    final harness = await open(tester, fullBasket: true);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect((harness.cart.clearCalls, harness.cart.addCalls.length), (0, 0));
    expect(find.byType(CartScreen), findsNothing);
  });
}
