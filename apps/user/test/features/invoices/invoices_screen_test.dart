import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/invoices/presentation/screens/invoices_screen.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/data/order_dto.dart';

import '../orders/support/order_fixtures.dart';
import '../orders/support/orders_harness.dart';

void main() {
  Future<void> open(WidgetTester tester, List<OrderDto> orders) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final harness = OrdersHarness();
    harness.orders.orders = orders;
    await tester.pumpWidget(harness.app(const InvoicesScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets('an invoice is offered only for a delivered order', (tester) async {
    await open(tester, [
      buildTrackedOrder(status: OrderStatus.delivered),
      buildTrackedOrder(id: 'order-2', status: OrderStatus.preparing),
      buildTrackedOrder(id: 'order-3', status: OrderStatus.cancelled),
    ]);

    expect(find.text('Chez Fatou'), findsOneWidget);
  });

  testWidgets('shows an explanation when nothing has been delivered yet', (tester) async {
    await open(tester, [buildTrackedOrder(status: OrderStatus.preparing)]);

    expect(find.text('Aucune facture pour le moment'), findsOneWidget);
  });

  testWidgets('opening an invoice shows the items, the amounts and a share button', (tester) async {
    await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);

    await tester.tap(find.text('Chez Fatou'));
    await tester.pumpAndSettle();

    expect(find.text('Articles'), findsOneWidget);
    expect(find.text('Sous-total'), findsOneWidget);
    expect(find.text('Partager la facture'), findsOneWidget);
  });

  testWidgets('the invoice list asks for removed orders too, so an invoice survives removing the order', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final harness = OrdersHarness();
    harness.orders.orders = [buildTrackedOrder(status: OrderStatus.delivered)];
    await tester.pumpWidget(harness.app(const InvoicesScreen()));
    await tester.pumpAndSettle();

    expect(harness.orders.includedRemoved, [true]);
    expect(find.text('Chez Fatou'), findsOneWidget);
  });

  testWidgets('each invoice shows a picture of what was ordered, in the list and in the invoice', (tester) async {
    await open(tester, [buildTrackedOrder(status: OrderStatus.delivered)]);

    expect(find.byType(AmansiImageTile), findsOneWidget);

    await tester.tap(find.text('Chez Fatou'));
    await tester.pumpAndSettle();

    expect(find.byType(AmansiImageTile), findsOneWidget);
    expect(find.text('2 × Cheeseburger'), findsOneWidget);
  });
}
