import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:amansi_table_orders/testing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/table_test_app.dart';

void main() {
  final noon = DateTime.utc(2026, 12, 31, 12);

  testWidgets('an order shows its time, its dishes, its state and how it is paid', (tester) async {
    await tester.pumpWidget(
      tableTestApp(
        TableOrderCard(
          order: testTableOrder('A', placedAt: noon, status: TableOrderStatus.served),
        ),
      ),
    );

    expect(find.text('Commande de 12:00'), findsOneWidget);
    expect(find.text('Riz au gras'), findsOneWidget);
    expect(find.text('Servie'), findsOneWidget);
    expect(find.text('Espèces'), findsOneWidget);
  });

  testWidgets('a refused order says why and that an app payment comes back', (tester) async {
    final refused = testTableOrder(
      'A',
      placedAt: noon,
      status: TableOrderStatus.rejected,
      payment: TablePayment.app,
      paid: true,
      reason: 'Plus de riz',
      refundable: true,
    );
    await tester.pumpWidget(tableTestApp(TableOrderCard(order: refused)));

    expect(find.text('Plus de riz'), findsOneWidget);
    expect(find.text('Le paiement est remboursé en totalité.'), findsOneWidget);
    expect(find.text('Payé'), findsNothing);
  });

  testWidgets('large letters fit a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const amount = MoneyDto(amountMinorUnits: 1250000, currency: 'XOF');

    await tester.pumpWidget(
      tableTestApp(
        Column(
          children: [
            TableOrderCard(order: testTableOrder('A', placedAt: noon, total: 1250000)),
            const TableBalanceCard(paid: amount, due: amount),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
