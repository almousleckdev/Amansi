import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';

import '../../support/test_orders.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> openHistory(WidgetTester tester) async {
    await app.open(tester);
    await tester.tap(find.byIcon(AmansiIcons.history.icon));
    await tester.pumpAndSettle();
  }

  testWidgets('the history keeps only finished orders, and opens them', (tester) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    app.orders.orders = [
      testOrder('9XHB'),
      testOrder('T6QA', status: OrderStatus.delivered),
      testOrder('R3FU', status: OrderStatus.rejected, statusReason: 'Un plat est épuisé'),
    ];
    await openHistory(tester);
    expect(find.text('T6QA'), findsOneWidget);
    expect(find.text('R3FU'), findsOneWidget);
    expect(find.text('9XHB').hitTestable(), findsNothing);

    await tester.tap(find.text('R3FU'));
    await tester.pumpAndSettle();
    expect(find.text('Commande R3FU'), findsOneWidget);
    expect(find.text('Un plat est épuisé'), findsOneWidget);
    expect(find.text('AMS-7K2QR3FU'), findsOneWidget);
    expect(find.text('Badalabougou'), findsOneWidget);
    expect(find.text('Total de vos plats'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));

  testWidgets('older orders come while scrolling', (tester) async {
    app.orders.orders = [
      for (var i = 10; i < 45; i++)
        testOrder(
          'D0$i',
          status: OrderStatus.delivered,
          paidAgo: Duration(minutes: i),
        ),
    ];
    await openHistory(tester);
    await tester.scrollUntilVisible(
      find.text('D044'),
      400,
      scrollable: find.descendant(of: find.byType(AmansiRefreshableList).last, matching: find.byType(Scrollable)).first,
    );

    expect(find.text('D044'), findsOneWidget);
  });

  testWidgets('an empty history says so', (tester) async {
    await openHistory(tester);

    expect(find.text('Aucune commande terminée'), findsOneWidget);
  });
}
