import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/payment/presentation/screens/payment_screen.dart';
import 'package:user_app/features/table_visit/data/table_visit.dart';
import 'package:user_app/features/table_visit/presentation/screens/table_bill_screen.dart';
import 'package:user_app/features/table_visit/presentation/screens/table_menu_screen.dart';
import 'package:user_app/features/table_visit/presentation/screens/table_order_screen.dart';
import 'package:user_app/features/table_visit/presentation/screens/table_visit_screen.dart';
import 'package:user_app/features/table_visit/presentation/widgets/open_table_banner.dart';
import 'package:user_app/features/user_auth/presentation/screens/phone_entry_screen.dart';

import 'support/fake_table_visit_repository.dart';
import 'support/table_harness.dart';
import 'support/test_order_at_table.dart';
import 'support/test_visit.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late FakeTableVisitRepository visits;
  late TableHarness harness;

  setUp(() {
    harness = TableHarness();
    visits = harness.visits;
  });

  Future<void> chooseADish(WidgetTester tester) async {
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/t/abc123');
    await tester.pumpAndSettle();
    await harness.tap(tester, find.text('Voir le menu'));
    await harness.tap(tester, find.byType(AmansiAddButton));
    await harness.tap(tester, find.text('Voir ma commande'));
  }

  testWidgets('a customer orders at the table and pays at the end in cash', (tester) async {
    await harness.start(tester);
    await chooseADish(tester);
    await harness.tap(tester, find.text('À la fin, en espèces'));
    await harness.tap(tester, find.text('Envoyer à la cuisine'));

    final order = visits.sent.single;
    expect((visits.tableCode, visits.partySize, order.payment), ('abc123', 2, TablePayment.cash));
    expect(order.dishes.single.quantity, 1);
    expect(order.total, order.dishes.single.lineTotal);
    expect(find.byType(TableVisitScreen), findsOneWidget);
    expect(find.byType(PaymentScreen), findsNothing);
    expect(find.byType(TableOrderStatusPill), findsOneWidget);
    await harness.leave(tester);
  }, variant: phones);

  testWidgets('paying in the app opens the payment, then comes back to the table', (tester) async {
    await harness.start(tester);
    await chooseADish(tester);
    await harness.tap(tester, find.text('Commander et payer'));
    expect(find.byType(PaymentScreen), findsOneWidget);
    await harness.tap(tester, find.byType(AmansiButton).last);
    await harness.tap(tester, find.byType(AmansiButton).last);

    expect(find.byType(PaymentScreen), findsNothing);
    expect(find.byType(TableVisitScreen), findsOneWidget);
    await harness.leave(tester);
  }, variant: phones);

  testWidgets('signing in is asked only when ordering, and the dishes are kept', (tester) async {
    harness.signedIn = false;
    await harness.start(tester, size: const Size(900, 1600));
    await chooseADish(tester);
    await harness.tap(tester, find.text('Commander et payer'));
    expect(find.byType(PhoneEntryScreen), findsOneWidget);
    expect(visits.sent, isEmpty);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    expect(find.byType(TableOrderScreen), findsOneWidget);
    expect(find.text('Cheeseburger'), findsOneWidget);
  });

  testWidgets('a retry sends the same request, so it is never ordered twice', (tester) async {
    await harness.start(tester);
    await chooseADish(tester);
    visits.failure = const ApiException(kind: ApiErrorKind.network);
    await harness.tap(tester, find.text('Commander et payer'));
    visits.failure = null;
    await harness.tap(tester, find.text('Commander et payer'));

    expect(visits.sent.map((order) => order.requestId).toSet(), hasLength(1));
    await harness.leave(tester);
  });

  testWidgets('a table used by someone else is explained', (tester) async {
    await harness.start(tester);
    await chooseADish(tester);
    visits.failure = const ApiException(kind: ApiErrorKind.conflict, code: 'TABLE_IN_USE');
    visits.tableInUse = true;
    await harness.tap(tester, find.text('Commander et payer'));

    expect(find.text('Cette table est déjà ouverte. Demandez à rejoindre vos amis.'), findsOneWidget);
    await harness.leave(tester);
  });

  testWidgets('a changed price makes the customer choose again', (tester) async {
    await harness.start(tester);
    await chooseADish(tester);
    visits.failure = const ApiException(kind: ApiErrorKind.conflict, code: 'TOTAL_CHANGED');
    await harness.tap(tester, find.text('Commander et payer'));

    expect(find.byType(TableMenuScreen), findsOneWidget);
    expect(tester.widget<AmansiButton>(find.byType(AmansiButton).last).onPressed, isNull);
    await harness.leave(tester);
  });

  testWidgets('scanning my own table again brings me back to it', (tester) async {
    visits.visits.add(testVisit(orders: [testOrderAtTable('a')]));
    await harness.start(tester);
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/t/abc123');
    await tester.pumpAndSettle();
    expect(find.text('Vous êtes déjà à cette table.'), findsOneWidget);
    await harness.tap(tester, find.text('Voir ma table'));

    expect(find.byType(TableVisitScreen), findsOneWidget);
    await harness.leave(tester);
  });

  testWidgets('dishes can be added after paying, on the same visit', (tester) async {
    visits.visits.add(
      testVisit(
        orders: [testOrderAtTable('a', status: TableOrderStatus.served, payment: TablePayment.app, paid: true)],
        paid: 5500,
      ),
    );
    await harness.openVisit(tester);
    expect(find.text('Voir le reçu'), findsOneWidget);
    await harness.tap(tester, find.text('Ajouter des plats'));
    await harness.tap(tester, find.byType(AmansiAddButton));
    await harness.tap(tester, find.text('Voir ma commande'));
    await harness.tap(tester, find.text('À la fin, en espèces'));
    await harness.tap(tester, find.text('Envoyer à la cuisine'));

    expect(visits.tableCode, isNull);
    expect(visits.visits.single.orders, hasLength(2));
    await harness.leave(tester);
  }, variant: phones);

  testWidgets('a waiting order can be cancelled, a cooking one cannot', (tester) async {
    visits.visits.add(
      testVisit(
        orders: [
          testOrderAtTable('cooking', status: TableOrderStatus.preparing),
          testOrderAtTable('waiting', payment: TablePayment.app, paid: true),
        ],
      ),
    );
    await harness.openVisit(tester);
    await harness.tap(tester, find.text('Annuler la commande'));
    expect(find.text('Vous serez remboursé en totalité.'), findsOneWidget);
    await harness.tap(tester, find.text('Annuler la commande').last);

    expect(visits.cancelled, ['waiting']);
    await harness.leave(tester);
  }, variant: phones);

  testWidgets('there is no receipt while cash is still to be paid', (tester) async {
    visits.visits.add(testVisit(orders: [testOrderAtTable('a', status: TableOrderStatus.served)], due: 5500));
    await harness.openVisit(tester);

    expect(find.text('Voir le reçu'), findsNothing);
    expect(find.text('Payez en espèces au restaurant avant de partir.'), findsOneWidget);
    await harness.leave(tester);
  });

  testWidgets('the receipt shows the restaurant, the dishes and how it was paid', (tester) async {
    visits.visits.add(
      testVisit(
        orders: [
          testOrderAtTable('a', status: TableOrderStatus.served, payment: TablePayment.app, paid: true),
          testOrderAtTable('b', status: TableOrderStatus.served, paid: true),
          testOrderAtTable('c', status: TableOrderStatus.rejected, payment: TablePayment.app, paid: true),
        ],
        paid: 11000,
        open: false,
      ),
    );
    await harness.openVisit(tester);
    expect(find.text('Ajouter des plats'), findsNothing);
    await harness.tap(tester, find.text('Voir le reçu'));

    expect(find.text('Chez Fatou'), findsOneWidget);
    expect(find.text('Badalabougou, Bamako'), findsOneWidget);
    expect(find.text('11\u202f000 FCFA'), findsOneWidget);
    expect(find.text("Payé dans l'application"), findsOneWidget);
    expect(find.text('Payé en espèces'), findsOneWidget);
    expect(find.text('5\u202f500 FCFA'), findsNWidgets(2));
    expect(find.text('Télécharger le reçu'), findsOneWidget);
  }, variant: phones);

  testWidgets('an open table stays one tap away, a closed one does not', (tester) async {
    visits.visits.add(testVisit(orders: [testOrderAtTable('a')]));
    await harness.start(tester, home: const OpenTableBanner());
    await harness.tap(tester, find.text('Table 5'));
    expect(find.byType(TableVisitScreen), findsOneWidget);
    await harness.leave(tester);

    visits.visits
      ..clear()
      ..add(testVisit(open: false));
    await harness.start(tester, home: const OpenTableBanner());
    expect(find.text('Table 5'), findsNothing);
  });

  TableVisit finishedMeal({bool cashAsked = false}) => testVisit(
    orders: [testOrderAtTable('a', status: TableOrderStatus.served)],
    due: 5500,
    canPay: true,
    cashAsked: cashAsked,
  );

  testWidgets('after the meal the whole amount is paid in the app', (tester) async {
    visits.visits.add(finishedMeal());
    await harness.openVisit(tester);
    expect(find.text('Payez en espèces au restaurant avant de partir.'), findsNothing);
    await harness.tap(tester, find.text('Payer 5\u202f500 FCFA'));
    await harness.tap(tester, find.text('Payer 5\u202f500 FCFA'));
    expect(tester.widget<PaymentScreen>(find.byType(PaymentScreen)).orderId, 'bill-1');
    await harness.tap(tester, find.byType(AmansiButton).last);
    await harness.tap(tester, find.byType(AmansiButton).last);

    expect(visits.calls, ['pay:5500']);
    expect(find.byType(TableBillScreen), findsNothing);
    expect(find.byType(TableVisitScreen), findsOneWidget);
    await harness.leave(tester);
  }, variant: phones);

  testWidgets('leaving the payment without paying cancels it', (tester) async {
    visits.visits.add(finishedMeal());
    await harness.openVisit(tester);
    await harness.tap(tester, find.text('Payer 5\u202f500 FCFA'));
    await harness.tap(tester, find.text('Payer 5\u202f500 FCFA'));
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    expect(visits.calls, ['pay:5500', 'cancelPayment']);
    expect(find.byType(TableBillScreen), findsOneWidget);
    await harness.leave(tester);
  });

  testWidgets('asking to pay in cash tells the restaurant, and the app stays possible', (tester) async {
    visits.visits.add(finishedMeal());
    await harness.openVisit(tester);
    await harness.tap(tester, find.text('Payer 5\u202f500 FCFA'));
    await harness.tap(tester, find.text('En espèces'));
    await harness.tap(tester, find.text('Prévenir le serveur'));

    expect(visits.calls, ['cash']);
    expect(find.text('Le restaurant est prévenu'), findsOneWidget);
    expect(find.text('Préparez 5\u202f500 FCFA en espèces. Le serveur arrive.'), findsOneWidget);
    expect(find.text('Payer 5\u202f500 FCFA'), findsNothing);
    await harness.tap(tester, find.text("Payer dans l'application"));
    expect(find.byType(PaymentScreen), findsOneWidget);
    await harness.leave(tester);
  }, variant: phones);

  testWidgets('an amount that changed meanwhile sends the customer back to the table', (tester) async {
    visits.visits.add(finishedMeal());
    await harness.openVisit(tester);
    await harness.tap(tester, find.text('Payer 5\u202f500 FCFA'));
    visits.failure = const ApiException(kind: ApiErrorKind.conflict, code: 'TABLE_ORDER_IN_PROGRESS');
    await harness.tap(tester, find.text('Payer 5\u202f500 FCFA'));

    expect(find.byType(TableBillScreen), findsNothing);
    expect(find.text("Une commande n'est pas encore servie. Vous paierez ensuite."), findsOneWidget);
    await harness.leave(tester);
  });

  testWidgets('paying fits a small phone with large letters', (tester) async {
    visits.visits.add(finishedMeal(cashAsked: true));
    await harness.openVisit(tester, size: const Size(320, 568), letters: 1.8);
    expect(tester.takeException(), isNull);
    await harness.leave(tester);

    visits.visits
      ..clear()
      ..add(finishedMeal());
    await harness.openVisit(tester, size: const Size(320, 568), letters: 1.8);
    await harness.tap(tester, find.text('Payer 5\u202f500 FCFA'));
    expect(tester.takeException(), isNull);
    await harness.leave(tester);
  }, variant: phones);

  testWidgets('everything fits a small phone with large letters', (tester) async {
    visits.visits.add(
      testVisit(
        orders: [
          testOrderAtTable('a', status: TableOrderStatus.served, payment: TablePayment.app, paid: true),
          testOrderAtTable('b', status: TableOrderStatus.preparing, payment: TablePayment.app, paid: true),
        ],
        paid: 11000,
      ),
    );
    await harness.openVisit(tester, size: const Size(320, 568), letters: 1.8);
    expect(tester.takeException(), isNull);
    await harness.tap(tester, find.text('Voir le reçu'));
    expect(tester.takeException(), isNull);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await harness.tap(tester, find.text('Ajouter des plats'));
    await harness.tap(tester, find.byType(AmansiAddButton));
    await harness.tap(tester, find.text('Voir ma commande'));
    expect(tester.takeException(), isNull);
    await harness.leave(tester);
  }, variant: phones);
}
