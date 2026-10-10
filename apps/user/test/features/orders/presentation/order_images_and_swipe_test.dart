import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/money/money_dto.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/features/orders/data/order_dto.dart';
import 'package:user_app/features/orders/data/order_line_dto.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/presentation/screens/orders_screen.dart';
import 'package:user_app/features/orders/presentation/widgets/order_details_dialog.dart';
import 'package:user_app/features/orders/presentation/widgets/order_item_thumbnails.dart';

import '../support/order_fixtures.dart';
import '../support/orders_harness.dart';

OrderLineDto _line(String name, {String? image, int quantity = 1}) => OrderLineDto(
  id: 'l-$name',
  productId: 'p-$name',
  productName: name,
  imageUrl: image,
  options: const ['Large'],
  optionIds: const ['o-1'],
  quantity: quantity,
  unitPrice: const MoneyDto(amountMinorUnits: 2500, currency: 'XOF'),
  lineTotal: MoneyDto(amountMinorUnits: 2500 * quantity, currency: 'XOF'),
);

void main() {
  Future<OrdersHarness> open(WidgetTester tester, List<OrderDto> orders) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final harness = OrdersHarness();
    harness.orders.orders = orders;
    await tester.pumpWidget(harness.app(const OrdersScreen()));
    await tester.pumpAndSettle();
    return harness;
  }

  Future<void> swipeLeft(WidgetTester tester, Finder item) async {
    await tester.drag(item, const Offset(-400, 0));
    await tester.pumpAndSettle();
  }

  group('pictures of what was ordered', () {
    testWidgets('each order card shows a picture for every item up to four, then how many more', (tester) async {
      await open(tester, [
        buildTrackedOrder(
          status: OrderStatus.delivered,
          lines: [
            for (final name in ['Burger', 'Pizza', 'Pasta', 'Salad', 'Cake', 'Juice']) _line(name),
          ],
        ),
      ]);

      expect(
        find.descendant(of: find.byType(OrderItemThumbnails), matching: find.byType(AmansiImageTile)),
        findsNWidgets(4),
      );
      expect(find.text('+2'), findsOneWidget);
    });

    testWidgets('a short order shows only its own items and no counter', (tester) async {
      await open(tester, [
        buildTrackedOrder(
          status: OrderStatus.delivered,
          lines: [_line('Burger', image: 'https://img.test/b.jpg')],
        ),
      ]);

      expect(
        find.descendant(of: find.byType(OrderItemThumbnails), matching: find.byType(AmansiImageTile)),
        findsOneWidget,
      );
      expect(find.textContaining('+'), findsNothing);
    });

    testWidgets('the order details show every item with its picture, options, unit price and line total', (
      tester,
    ) async {
      final harness = OrdersHarness();
      await tester.pumpWidget(
        harness.app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showOrderDetailsDialog(
                context,
                buildTrackedOrder(
                  status: OrderStatus.delivered,
                  deliveredAt: DateTime.utc(2026, 9, 26, 13),
                  paidAt: DateTime.utc(2026, 9, 26, 12, 5),
                  lines: [
                    _line('Burger', image: 'https://img.test/b.jpg', quantity: 2),
                    _line('Pizza'),
                  ],
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byType(AmansiImageTile), findsNWidgets(2));
      expect(find.text('2 × Burger'), findsOneWidget);
      expect(find.text('1 × Pizza'), findsOneWidget);
      expect(find.text('Large'), findsNWidgets(2));
      expect(find.textContaining('2 × '), findsWidgets);
      expect(find.text('Chez Fatou'), findsWidgets);
      expect(find.textContaining('AMS-0001'), findsOneWidget);
      expect(find.text('Articles'), findsOneWidget);
      expect(find.text('Suivi'), findsOneWidget);
      expect(find.text('Livrée'), findsOneWidget);
      expect(find.text('Payée'), findsOneWidget);
      expect(find.textContaining('ACI 2000'), findsOneWidget);
    });
  });

  group('swiping an order to the left', () {
    testWidgets('a delivered order offers details and delete', (tester) async {
      await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);

      await swipeLeft(tester, find.text('Chez Fatou'));

      expect(find.text('Détails'), findsOneWidget);
      expect(find.text('Supprimer'), findsOneWidget);
    });

    testWidgets('an order still in progress can only show its details', (tester) async {
      await open(tester, [buildTrackedOrder(status: OrderStatus.preparing)]);

      await swipeLeft(tester, find.text('Chez Fatou'));

      expect(find.text('Détails'), findsOneWidget);
      expect(find.text('Supprimer'), findsNothing);
    });

    testWidgets('the details action opens the full order details', (tester) async {
      await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);

      await swipeLeft(tester, find.text('Chez Fatou'));
      await tester.tap(find.text('Détails'));
      await tester.pumpAndSettle();

      expect(find.byType(OrderDetailsDialog), findsOneWidget);
    });

    testWidgets('deleting asks first, then removes the order from the list', (tester) async {
      final harness = await open(tester, [
        buildTrackedOrder(status: OrderStatus.delivered),
        buildTrackedOrder(id: 'order-2', status: OrderStatus.cancelled),
      ]);

      await swipeLeft(tester, find.text('Chez Fatou').first);
      await tester.tap(find.text('Supprimer').first);
      await tester.pumpAndSettle();
      expect(find.text('Retirer cette commande ?'), findsOneWidget);
      expect(harness.orders.removed, isEmpty);

      await tester.tap(find.text('Retirer'));
      await tester.pumpAndSettle();

      expect(harness.orders.removed, ['order-1']);
      expect(find.text('Chez Fatou'), findsOneWidget);
      expect(find.text('Commande retirée'), findsOneWidget);
    });

    testWidgets('cancelling the question keeps the order', (tester) async {
      final harness = await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);

      await swipeLeft(tester, find.text('Chez Fatou'));
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();

      expect(harness.orders.removed, isEmpty);
      expect(find.text('Chez Fatou'), findsOneWidget);
    });

    testWidgets('a refused removal keeps the order and says why', (tester) async {
      final harness = await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);
      harness.orders.removeError = const ApiException(
        kind: ApiErrorKind.domainRuleViolated,
        code: 'ORDER_NOT_REMOVABLE',
        detail: 'cannot remove',
      );

      await swipeLeft(tester, find.text('Chez Fatou'));
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retirer'));
      await tester.pumpAndSettle();

      expect(find.text('Chez Fatou'), findsOneWidget);
      expect(find.text('Une commande en cours ne peut pas être retirée.'), findsOneWidget);
    });

    testWidgets('the review and refund tabs can be swiped too', (tester) async {
      await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);

      await tester.tap(find.text('À évaluer'));
      await tester.pumpAndSettle();
      await swipeLeft(tester, find.text('Chez Fatou'));

      expect(find.text('Supprimer'), findsOneWidget);
    });
  });
}
