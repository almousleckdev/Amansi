import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:amansi_table_orders/testing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/table_service/data/dining_room.dart';
import 'package:vendor_app/features/table_service/data/room_table_state.dart';
import 'package:vendor_app/features/table_service/data/table_visit.dart';

import '../../support/test_orders.dart';
import '../../support/test_visits.dart';
import '../../support/vendor_test_app.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  TableOrder served(String id, String by, int total) => testTableOrder(
    id,
    status: TableOrderStatus.served,
    total: total,
    orderedBy: 'person-$by',
    placedAt: noon.subtract(const Duration(minutes: 2)),
  );

  TableVisit friends({List<WaitingPerson> waiting = const [], TableCall? call}) => testVisit(
    6,
    orders: [served('A', 'Awa', 9000), served('M', 'Moussa', 6500)],
    people: [
      testTablePerson('Awa', due: 9000),
      testTablePerson('Moussa', due: 6500),
      testTablePerson('Fanta', dishes: 0),
    ],
    waiting: waiting,
    call: call,
  );

  const water = TableCall(id: 'call-1', reason: TableCallReason.waterOrCutlery);

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> openRoom(WidgetTester tester) async {
    await app.open(tester);
    await tap(tester, find.text('Salle'));
  }

  Future<void> openTable(WidgetTester tester) async {
    await openRoom(tester);
    await tap(tester, find.text('Table 6'));
  }

  Future<void> letMessageGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  test('a table that calls comes before every other one', () {
    final room = DiningRoom(
      takesOrders: true,
      tables: const [],
      visits: [
        testVisit(
          1,
          orders: [testTableOrder('a', status: TableOrderStatus.placed, placedAt: noon)],
        ),
        testVisit(
          2,
          orders: [testTableOrder('b', status: TableOrderStatus.served, placedAt: noon)],
          call: water,
        ),
      ],
    );

    expect([for (final visit in room.takenTables) visit.tableNumber], [2, 1]);
  });

  test('one person waiting to pay in cash is seen in the room', () {
    final visit = testVisit(
      6,
      orders: [served('A', 'Awa', 9000)],
      people: [testTablePerson('Awa', due: 9000, cashAskedAt: noon)],
    );

    expect(visit.state, RoomTableState.wantsToPayCash);
  });

  testWidgets('the room says who is at the table and answers the call', (tester) async {
    app.tables.visits = [friends(call: water)];
    await openRoom(tester);

    expect(find.textContaining('Awa, Moussa, Fanta'), findsOneWidget);
    expect(find.text('Appelle le serveur'), findsOneWidget);
    expect(find.text("De l'eau ou des couverts"), findsOneWidget);
    await tap(tester, find.text("J'y vais"));

    expect(app.tables.actions, ['answer call-1']);
    await letMessageGo(tester);
  }, variant: phones);

  testWidgets('the restaurant lets a friend in', (tester) async {
    app.tables.visits = [
      friends(
        waiting: const [WaitingPerson(requestId: 'request-1', name: 'Sékou Diarra')],
      ),
    ];
    await openTable(tester);
    expect(find.text('Sékou Diarra veut rejoindre la table'), findsOneWidget);
    await tap(tester, find.text('Accepter'));

    expect(app.tables.actions, ['let in request-1']);
  }, variant: phones);

  testWidgets('the cash of one person is collected alone', (tester) async {
    app.tables.visits = [friends()];
    await openTable(tester);
    expect(find.text('Encaisser toute la table'), findsOneWidget);
    await tap(tester, find.text('Encaisser une personne'));
    await tap(tester, find.text('Moussa, 6\u202f500 FCFA'));
    expect(find.text('Moussa, à encaisser'), findsOneWidget);
    await tap(tester, find.widgetWithText(AmansiButton, "J'ai reçu les espèces"));

    expect(app.tables.actions, ['collect visit6 6500 6500 person-Moussa']);
    await letMessageGo(tester);
  }, variant: phones);

  testWidgets('only someone who owes nothing can be removed', (tester) async {
    app.tables.visits = [friends()];
    await openTable(tester);
    await tap(tester, find.text('Retirer'));
    expect(find.text('Retirer Fanta de la table ?'), findsOneWidget);
    await tap(tester, find.text('Retirer').last);

    expect(app.tables.actions, ['remove person-Fanta']);
  }, variant: phones);

  testWidgets('a shared table fits a small phone with large letters', (tester) async {
    app.tables.visits = [
      friends(
        call: water,
        waiting: const [WaitingPerson(requestId: 'request-1', name: 'Sékou')],
      ),
    ];
    await openTable(tester);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  }, variant: phones);
}
