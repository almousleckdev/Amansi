import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:amansi_table_orders/testing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/bookings/presentation/providers/booking_setup_provider.dart';
import 'package:vendor_app/features/orders/presentation/providers/order_board_provider.dart';
import 'package:vendor_app/features/restaurant/presentation/widgets/today_figures.dart';
import 'package:vendor_app/features/table_service/data/visit_outcome.dart';
import 'package:vendor_app/features/table_service/presentation/screens/table_visit_screen.dart';
import 'package:vendor_app/features/table_service/presentation/widgets/dining_room_view.dart';
import 'package:vendor_app/features/table_service/presentation/widgets/taken_table_card.dart';

import '../../support/test_bookings.dart';
import '../../support/test_orders.dart';
import '../../support/test_visits.dart';
import '../../support/vendor_test_app.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  TableOrder order(
    String id, {
    TableOrderStatus status = TableOrderStatus.placed,
    TablePayment payment = TablePayment.cash,
    bool paid = false,
  }) => testTableOrder(
    id,
    status: status,
    payment: payment,
    paid: paid,
    placedAt: noon.subtract(const Duration(minutes: 2)),
  );

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.widgetWithText(AmansiButton, label).last;

  Future<void> letMessageGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  Future<void> openRoom(WidgetTester tester) async {
    await app.open(tester);
    await tap(tester, find.text('Salle'));
  }

  testWidgets('a table order arrives with the deliveries, marked with its table and how it is paid', (tester) async {
    app.orders.orders = [testOrder('9XHB')];
    app.tables.visits = [
      testVisit(6, orders: [order('T1')]),
      testVisit(7, orders: [order('T2', payment: TablePayment.app, paid: true)]),
    ];
    await app.open(tester);

    expect(find.byWidgetPredicate((widget) => widget is AmansiCountBadge && widget.count == 3), findsNWidgets(2));
    expect(find.text('Table 6'), findsOneWidget);
    expect(find.text('Espèces'), findsOneWidget);
    expect(find.text('13:00'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Table 7'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Payé'), findsOneWidget);
  }, variant: phones);

  testWidgets('an order goes from accepted to served without asking for a rider', (tester) async {
    app.tables.visits = [
      testVisit(6, orders: [order('T1')]),
    ];
    await app.open(tester);
    await tap(tester, button('Accepter'));
    await letMessageGo(tester);
    await tap(tester, find.text('En cuisine 1'));
    await tap(tester, button('Commencer la préparation'));
    await letMessageGo(tester);
    await tap(tester, button('Servie à table'));

    expect(app.tables.actions, ['accept T1', 'prepare T1', 'serve T1']);
    expect(find.text('En cuisine 0'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: phones);

  testWidgets('refusing promises a refund only when the order was paid in the app', (tester) async {
    app.tables.visits = [
      testVisit(6, orders: [order('T1')]),
    ];
    await app.open(tester);
    await tap(tester, button('Refuser'));
    expect(find.text('Refuser et rembourser'), findsNothing);
    await tap(tester, find.text('Un plat est épuisé'));
    await tap(tester, button('Refuser la commande'));

    expect(app.tables.actions, ['reject T1 Un plat est épuisé']);
    expect(find.text('Commande refusée. Le client est prévenu.'), findsOneWidget);
    await letMessageGo(tester);
  });

  testWidgets('the room shows each table and the cash still to collect', (tester) async {
    app.bookingSetup.tables = [testDiningTable(1), testDiningTable(2, seats: 2), testDiningTable(3)];
    app.tables.visits = [
      testVisit(1, orders: [order('T1', status: TableOrderStatus.served)]),
      testVisit(3, orders: [order('T3', status: TableOrderStatus.served, paid: true)]),
    ];
    await openRoom(tester);

    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.text('À encaisser : 5\u202f500 FCFA'), findsOneWidget);
    expect(find.text('Prête à libérer'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Tables libres'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('1 table, 2 places'), findsOneWidget);
    expect(find.text('2 places'), findsOneWidget);
  }, variant: phones);

  testWidgets('the tables with customers fill the width, the one to confirm first', (tester) async {
    app.bookingSetup.tables = [testDiningTable(1), testDiningTable(2), testDiningTable(3)];
    app.tables.visits = [
      testVisit(1, orders: [order('T1', status: TableOrderStatus.served)]),
      testVisit(3, orders: [order('T3')]),
    ];
    await openRoom(tester);

    final cards = tester.widgetList<TakenTableCard>(find.byType(TakenTableCard));
    expect([for (final card in cards) card.visit.tableNumber], [3, 1]);
    final widths = {for (final card in cards) tester.getSize(find.byWidget(card)).width};
    final fills = {
      for (final card in cards)
        tester.getSize(find.descendant(of: find.byWidget(card), matching: find.byType(AmansiSectionCard))).width,
    };
    expect(widths, hasLength(1));
    expect(fills, widths);
  }, variant: phones);

  testWidgets('collecting cash gives the change, then the table can be freed', (tester) async {
    app.bookingSetup.tables = [testDiningTable(1)];
    app.tables.visits = [
      testVisit(1, orders: [order('T1', status: TableOrderStatus.served)]),
    ];
    await openRoom(tester);
    await tap(tester, find.text('Table 1'));
    expect(find.text('Libérer la table'), findsNothing);
    await tap(tester, button('Encaisser en espèces'));
    await tap(tester, find.text('10\u202f000'));
    expect(find.text('4\u202f500 FCFA'), findsOneWidget);
    await tap(tester, button("J'ai reçu les espèces"));
    expect(app.tables.actions, ['collect visit1 5500 10000']);
    await letMessageGo(tester);

    await tap(tester, button('Libérer la table'));
    await tap(tester, find.text('Libérer la table').last);
    expect(app.tables.actions.last, 'free visit1');
    expect(find.text('Tables libres'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: phones);

  testWidgets('too little cash cannot be recorded', (tester) async {
    app.bookingSetup.tables = [testDiningTable(1)];
    app.tables.visits = [
      testVisit(1, orders: [order('T1', status: TableOrderStatus.served)]),
    ];
    await openRoom(tester);
    await tap(tester, find.text('Table 1'));
    await tap(tester, button('Encaisser en espèces'));
    await tap(tester, find.text('Autre'));
    await tester.enterText(find.byType(EditableText), '5000');
    await tester.pumpAndSettle();

    expect(find.text('Il manque'), findsOneWidget);
    await tap(tester, button("J'ai reçu les espèces"));
    expect(app.tables.actions, isEmpty);
  });

  testWidgets('a customer who leaves without paying is recorded with a reason', (tester) async {
    app.bookingSetup.tables = [testDiningTable(1)];
    app.tables.visits = [
      testVisit(1, orders: [order('T1', status: TableOrderStatus.served)]),
    ];
    await openRoom(tester);
    await tap(tester, find.text('Table 1'));
    await tap(tester, button('Parti sans payer'));
    await tester.enterText(find.byType(EditableText), 'Parti pendant le service');
    await tester.pumpAndSettle();
    await tap(tester, button('Parti sans payer'));

    expect(app.tables.actions, ['unpaid visit1 Parti pendant le service']);
    await letMessageGo(tester);
  });

  testWidgets('staff who may not collect see the amount but no cash button', (tester) async {
    app.account.account = VendorAccount(
      staffId: 'fanta',
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
      permissions: {VendorPermission.orderRead, VendorPermission.orderUpdate, VendorPermission.locationRead},
    );
    app.bookingSetup.tables = [testDiningTable(1)];
    app.tables.visits = [
      testVisit(1, orders: [order('T1', status: TableOrderStatus.served)]),
    ];
    await openRoom(tester);
    await tap(tester, find.text('Table 1'));

    expect(find.text('Reste à payer'), findsOneWidget);
    expect(find.text('Encaisser en espèces'), findsNothing);
    expect(find.text('Parti sans payer'), findsNothing);
  });

  testWidgets('a table that changed meanwhile is explained', (tester) async {
    app.bookingSetup.tables = [testDiningTable(1)];
    app.tables.visits = [
      testVisit(1, orders: [order('T1', status: TableOrderStatus.served)]),
    ];
    await openRoom(tester);
    await tap(tester, find.text('Table 1'));
    await tap(tester, button('Encaisser en espèces'));
    app.tables.failure = const ApiException(kind: ApiErrorKind.conflict, code: 'CASH_DUE_CHANGED');
    await tap(tester, button("J'ai reçu les espèces"));

    expect(find.text('Le montant vient de changer. Vérifiez-le avec le client.'), findsOneWidget);
    await letMessageGo(tester);
  });

  testWidgets('ordering at the table is turned on from the room', (tester) async {
    app.tables.enabled = false;
    app.bookingSetup.tables = [testDiningTable(1)];
    await openRoom(tester);
    await tap(tester, find.byType(AmansiSwitch));

    expect(app.tables.actions, ['ordering true']);
    expect(find.byType(AmansiSwitch), findsNothing);
  }, variant: phones);

  testWidgets('the first table added takes orders at once', (tester) async {
    app.tables.enabled = false;
    await openRoom(tester);
    app.tables.enabled = true;
    app.bookingSetup.tables = [testDiningTable(1)];
    final container = ProviderScope.containerOf(tester.element(find.byType(DiningRoomView)));
    container.invalidate(bookingSetupProvider);
    await tester.pumpAndSettle();

    expect(find.text('Tables libres'), findsOneWidget);
    expect(find.byType(AmansiSwitch), findsNothing);
  });

  testWidgets('the visits left unpaid can be listed apart', (tester) async {
    app.bookingSetup.tables = [testDiningTable(1)];
    app.tables.visits = [
      testVisit(1, paid: 5500, due: 0, outcome: VisitOutcome.settled),
      testVisit(2, outcome: VisitOutcome.leftUnpaid, unpaid: 4500, closeReason: 'Parti vite'),
    ];
    await openRoom(tester);
    await tap(tester, find.text('Visites terminées'));
    expect(find.textContaining('Table 1'), findsOneWidget);
    await tap(tester, find.text('Parti sans payer'));
    expect(find.textContaining('Table 1'), findsNothing);
    await tap(tester, find.textContaining('Table 2'));

    expect(find.text('Parti vite'), findsOneWidget);
    expect(find.text('Libérer la table'), findsNothing);
  });

  testWidgets('the owner decides whether staff can collect cash', (tester) async {
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
    await tap(tester, find.text('Équipe'));
    await tap(tester, find.byType(AmansiSwitch));

    expect(app.tables.actions, ['staff true']);
  });

  testWidgets('a tapped alert opens the table', (tester) async {
    app.tables.visits = [
      testVisit(6, orders: [order('T1')]),
    ];
    await app.open(tester);
    app.push.tapController.add(const PushTap(type: 'NEW_TABLE_ORDER', visitId: 'visit6'));
    await tester.pumpAndSettle();

    expect(find.byType(TableVisitScreen), findsOneWidget);
  });

  testWidgets('a table that wants to pay in cash stands out, in the room and on its page', (tester) async {
    app.bookingSetup.tables = [testDiningTable(1), testDiningTable(2)];
    app.tables.visits = [
      testVisit(1, orders: [order('T1', status: TableOrderStatus.served)], cashAsked: true),
      testVisit(2, orders: [order('T2', status: TableOrderStatus.served)], payingInApp: true),
    ];
    await openRoom(tester);
    expect(find.text('Veut payer en espèces'), findsOneWidget);
    expect(find.text("Paie dans l'application"), findsOneWidget);
    await tap(tester, find.text('Table 1'));

    expect(find.text('Veut payer en espèces'), findsOneWidget);
  }, variant: phones);

  testWidgets('collecting cash refreshes the money of the day', (tester) async {
    app.bookingSetup.tables = [testDiningTable(1)];
    app.tables.visits = [
      testVisit(1, orders: [order('T1', status: TableOrderStatus.served)]),
    ];
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
    final asked = app.money.salesPeriods.length;
    expect(asked, greaterThan(0));
    final container = ProviderScope.containerOf(tester.element(find.byType(TodayFigures)));
    await container.read(orderBoardProvider.notifier).changeTable((tables) async {});
    await tester.pumpAndSettle();

    expect(app.money.salesPeriods.length, greaterThan(asked));
  });

  testWidgets('large letters fit a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    app.bookingSetup.tables = [testDiningTable(1), testDiningTable(2), testDiningTable(3)];
    app.tables.visits = [
      testVisit(
        1,
        orders: [
          order('T1'),
          order('T2', status: TableOrderStatus.served),
        ],
      ),
      testVisit(2, orders: [order('T3', status: TableOrderStatus.preparing)]),
    ];
    await openRoom(tester);
    expect(tester.takeException(), isNull);
    await tap(tester, find.text('Table 1'));
    expect(tester.takeException(), isNull);
    await tap(tester, button('Encaisser en espèces'));
    expect(tester.takeException(), isNull);
  }, variant: phones);
}
