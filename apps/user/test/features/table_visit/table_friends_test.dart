import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:amansi_table_orders/testing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/table_visit/data/join_request_status.dart';
import 'package:user_app/features/table_visit/data/open_table_payment.dart';
import 'package:user_app/features/table_visit/data/table_visit.dart';
import 'package:user_app/features/table_visit/presentation/screens/table_visit_screen.dart';

import 'support/fake_table_visit_repository.dart';
import 'support/table_harness.dart';
import 'support/test_order_at_table.dart';
import 'support/test_visit.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late TableHarness harness;
  late FakeTableVisitRepository visits;

  setUp(() {
    harness = TableHarness();
    visits = harness.visits;
  });

  TableOrder served(String id, {required String by, int total = 5500, bool paid = false, String? paidBy}) =>
      testTableOrder(
        id,
        status: TableOrderStatus.served,
        total: total,
        paid: paid,
        orderedBy: 'person-$by',
        paidBy: paidBy == null ? null : 'person-$paidBy',
        placedAt: DateTime.utc(2027, 1, 1, 20),
      );

  TableVisit withMoussa({int mine = 9000, int his = 6500, bool mineServed = true, bool allServed = true}) => testVisit(
    orders: [
      if (mine > 0) served('a', by: 'Awa', total: mine),
      if (his > 0) served('b', by: 'Moussa', total: his),
    ],
    due: mine + his,
    canPay: allServed,
    company: [
      testTablePerson('Awa', me: true, due: mine, canPay: mineServed && mine > 0),
      testTablePerson('Moussa', due: his, canPay: allServed && his > 0),
    ],
  );

  group('joining', () {
    testWidgets('a table in use can be joined once someone accepts', (tester) async {
      visits.tableInUse = true;
      await harness.scan(tester);
      expect(find.text('Cette table est déjà ouverte. Demandez à rejoindre vos amis.'), findsOneWidget);
      await harness.tap(tester, find.text('Rejoindre la table'));
      expect(find.text('Demande envoyée'), findsOneWidget);

      visits.visits.add(testVisit());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(visits.calls, ['join:abc123']);
      expect(find.byType(TableVisitScreen), findsOneWidget);
      await harness.leave(tester);
    }, variant: phones);

    testWidgets('a refusal is said, and the request can be sent again', (tester) async {
      visits.tableInUse = true;
      await harness.scan(tester);
      await harness.tap(tester, find.text('Rejoindre la table'));
      visits.answer = JoinRequestStatus.refused;
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text("Votre demande n'a pas été acceptée."), findsOneWidget);
      expect(find.text('Rejoindre la table'), findsOneWidget);
      await harness.leave(tester);
    });

    testWidgets('a request nobody answered is told apart from a refusal', (tester) async {
      visits.tableInUse = true;
      await harness.scan(tester);
      await harness.tap(tester, find.text('Rejoindre la table'));
      visits.answer = JoinRequestStatus.closed;
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text("Personne n'a répondu. Vous pouvez demander de nouveau."), findsOneWidget);
      await harness.leave(tester);
    });

    testWidgets('a request can be cancelled', (tester) async {
      visits.tableInUse = true;
      await harness.scan(tester);
      await harness.tap(tester, find.text('Rejoindre la table'));
      await harness.tap(tester, find.text('Annuler la demande'));

      expect(visits.calls.last, 'withdraw:request-1');
      expect(find.text('Rejoindre la table'), findsOneWidget);
      await harness.leave(tester);
    });

    testWidgets('someone at the table accepts a friend', (tester) async {
      visits.visits.add(
        testVisit(
          orders: [testOrderAtTable('a')],
          waiting: const [WaitingPerson(requestId: 'request-9', name: 'Moussa')],
        ),
      );
      await harness.openVisit(tester);
      expect(find.text('Cette personne pourra commander et voir vos plats.'), findsOneWidget);
      await harness.tap(tester, find.text('Accepter'));

      expect(visits.calls, ['accept:request-9']);
      await harness.leave(tester);
    }, variant: phones);
  });

  group('sharing the table', () {
    testWidgets('everyone is listed and only my own waiting order can be cancelled', (tester) async {
      visits.visits.add(
        testVisit(
          orders: [
            testOrderAtTable('a', orderedBy: 'person-Awa'),
            testOrderAtTable('b', orderedBy: 'person-Moussa'),
          ],
          due: 11000,
          company: [testTablePerson('Awa', me: true, due: 5500), testTablePerson('Moussa', due: 5500)],
        ),
      );
      await harness.openVisit(tester);

      expect(find.text('À cette table'), findsOneWidget);
      expect(find.text('Vous'), findsNWidgets(2));
      expect(find.text('Moussa'), findsNWidgets(2));
      expect(find.text('Annuler la commande', skipOffstage: false), findsOneWidget);
      await harness.leave(tester);
    });

    testWidgets('someone who owes nothing can leave', (tester) async {
      visits.visits.add(withMoussa(mine: 0));
      await harness.openVisit(tester);
      await harness.tap(tester, find.text('Quitter la table'));
      await harness.tap(tester, find.text('Quitter la table').last);

      expect(visits.calls, ['leave']);
      expect(find.byType(TableVisitScreen), findsNothing);
      await harness.leave(tester);
    }, variant: phones);

    testWidgets('someone who still owes is not offered to leave', (tester) async {
      visits.visits.add(withMoussa());
      await harness.openVisit(tester);

      expect(find.text('Quitter la table', skipOffstage: false), findsNothing);
      await harness.leave(tester);
    });
  });

  group('paying', () {
    testWidgets('I pay my own dishes', (tester) async {
      visits.visits.add(withMoussa());
      await harness.openVisit(tester);
      await harness.tap(tester, find.text('Payer'));
      expect(find.text('15\u202f500 FCFA, avec les plats de Moussa'), findsOneWidget);
      await harness.tap(tester, find.text('Payer 9\u202f000 FCFA'));

      expect(visits.calls, ['payMine:9000']);
      await harness.leave(tester);
    }, variant: phones);

    testWidgets('I pay the whole table', (tester) async {
      visits.visits.add(withMoussa());
      await harness.openVisit(tester);
      await harness.tap(tester, find.text('Payer'));
      await harness.tap(tester, find.text('Toute la table'));
      await harness.tap(tester, find.text('Payer 15\u202f500 FCFA'));

      expect(visits.calls, ['pay:15500']);
      await harness.leave(tester);
    });

    testWidgets('my dishes in cash do not ask for the whole table', (tester) async {
      visits.visits.add(withMoussa());
      await harness.openVisit(tester);
      await harness.tap(tester, find.text('Payer'));
      await harness.tap(tester, find.text('En espèces'));
      await harness.tap(tester, find.text('Prévenir le serveur'));

      expect(visits.calls, ['cashMine']);
      await harness.leave(tester);
    });

    testWidgets('the whole table waits for the last dish', (tester) async {
      visits.visits.add(withMoussa(allServed: false));
      await harness.openVisit(tester);
      await harness.tap(tester, find.text('Payer'));
      expect(find.text('15\u202f500 FCFA, quand tous les plats seront servis'), findsOneWidget);
      await harness.tap(tester, find.text('Toute la table'));

      expect(find.text('Payer 9\u202f000 FCFA'), findsOneWidget);
      await harness.leave(tester);
    });

    testWidgets('while a friend pays, nobody else can start', (tester) async {
      final table = withMoussa();
      visits.visits.add(
        testVisit(
          orders: table.orders,
          due: 15500,
          canPay: true,
          company: table.people,
          payment: OpenTablePayment(
            id: 'bill-1',
            amount: table.dueInCash,
            deadline: DateTime.utc(2026, 1, 1, 0, 15),
            isMine: false,
            payerId: 'person-Moussa',
          ),
        ),
      );
      await harness.openVisit(tester);

      expect(find.text('Moussa est en train de payer.', skipOffstage: false), findsOneWidget);
      expect(find.text('Payer'), findsNothing);
      await harness.leave(tester);
    });

    testWidgets('my receipt lists what I paid, for me and for a friend', (tester) async {
      visits.visits.add(
        testVisit(
          open: false,
          orders: [
            served('a', by: 'Awa', total: 9000, paid: true, paidBy: 'Awa'),
            served('b', by: 'Moussa', total: 6500, paid: true, paidBy: 'Awa'),
            served('c', by: 'Fanta', total: 2500, paid: true),
          ],
          paid: 18000,
          company: [
            testTablePerson('Awa', me: true, paid: 9000),
            testTablePerson('Moussa', paid: 6500),
            testTablePerson('Fanta', paid: 2500),
          ],
        ),
      );
      await harness.openVisit(tester);
      await harness.tap(tester, find.text('Voir le reçu'));

      expect(find.text('15\u202f500 FCFA'), findsWidgets);
      expect(find.text('18\u202f000 FCFA'), findsNothing);
      await harness.leave(tester);
    });
  });

  group('calling the waiter', () {
    testWidgets('a reason is chosen, then the restaurant is told', (tester) async {
      visits.visits.add(testVisit(orders: [testOrderAtTable('a')]));
      await harness.openVisit(tester);
      await harness.tap(tester, find.text('Appeler le serveur'));
      await harness.tap(tester, find.text("De l'eau ou des couverts"));
      await harness.tap(tester, find.text('Appeler'));

      expect(visits.calls, ['call:WATER_OR_CUTLERY']);
      await harness.leave(tester);
    }, variant: phones);

    testWidgets('an answered call says the waiter is coming', (tester) async {
      visits.visits.add(
        testVisit(
          orders: [testOrderAtTable('a')],
          call: TableCall(
            id: 'call-1',
            reason: TableCallReason.waterOrCutlery,
            answeredAt: DateTime.utc(2026),
            nextCallAt: DateTime.utc(2026, 1, 1, 0, 2),
          ),
        ),
      );
      await harness.openVisit(tester);

      expect(find.text("Le serveur arrive : de l'eau ou des couverts"), findsOneWidget);
      expect(find.text('Appeler le serveur'), findsNothing);
      await harness.leave(tester);
    });

    testWidgets('nobody can call before ordering', (tester) async {
      visits.visits.add(testVisit());
      await harness.openVisit(tester);

      expect(find.text('Appeler le serveur'), findsNothing);
      await harness.leave(tester);
    });
  });

  testWidgets('a shared table fits a small phone with large letters', (tester) async {
    final table = withMoussa();
    visits.visits.add(
      testVisit(
        orders: table.orders,
        due: 15500,
        canPay: true,
        company: table.people,
        waiting: const [WaitingPerson(requestId: 'request-9', name: 'Aboubacrine')],
      ),
    );
    await harness.openVisit(tester, size: const Size(320, 568), letters: 1.8);
    await harness.tap(tester, find.text('Appeler le serveur'));
    await harness.tap(tester, find.text('Appeler'));
    await harness.tap(tester, find.text('Payer'));

    expect(tester.takeException(), isNull);
    await harness.leave(tester);
  }, variant: phones);
}
