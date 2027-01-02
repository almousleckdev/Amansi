import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:amansi_table_orders/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/table_service/data/dining_room.dart';
import 'package:vendor_app/features/table_service/data/room_table_state.dart';
import 'package:vendor_app/features/table_service/data/table_visit.dart';
import 'package:vendor_app/features/table_service/data/visit_outcome.dart';
import 'package:vendor_app/features/table_service/presentation/cash_suggestions.dart';

import '../../support/test_orders.dart';
import '../../support/test_visits.dart';

void main() {
  TableOrder order(String id, TableOrderStatus status, {bool paid = false}) =>
      testTableOrder(id, status: status, paid: paid, placedAt: noon);

  test('the room says what to do next at each table', () {
    RoomTableState stateOf(List<TableOrder> orders) => testVisit(1, orders: orders).state;

    expect(
      stateOf([order('a', TableOrderStatus.preparing), order('b', TableOrderStatus.placed)]),
      RoomTableState.toConfirm,
    );
    expect(
      stateOf([order('a', TableOrderStatus.served), order('b', TableOrderStatus.accepted)]),
      RoomTableState.cooking,
    );
    expect(stateOf([order('a', TableOrderStatus.served)]), RoomTableState.toCollect);
    expect(stateOf([order('a', TableOrderStatus.served, paid: true)]), RoomTableState.readyToFree);
    expect(stateOf([order('a', TableOrderStatus.rejected)]), RoomTableState.readyToFree);
  });

  test('a customer who waits to pay comes right after the orders to confirm', () {
    final served = [order('a', TableOrderStatus.served)];
    final room = DiningRoom(
      takesOrders: true,
      tables: const [],
      visits: [
        testVisit(1, orders: served),
        testVisit(2, orders: [order('b', TableOrderStatus.preparing)]),
        testVisit(3, orders: served, payingInApp: true),
        testVisit(4, orders: served, cashAsked: true),
        testVisit(5, orders: [order('c', TableOrderStatus.placed)]),
      ],
    );

    expect([for (final visit in room.takenTables) visit.tableNumber], [5, 4, 2, 1, 3]);
  });

  test('the cash suggestions start with the exact amount and only go up', () {
    expect(cashSuggestions(19500), [19500, 20000]);
    expect(cashSuggestions(12300), [12300, 13000, 15000, 20000]);
    expect(cashSuggestions(10000), [10000]);
  });

  test('a visit read from the server keeps its money apart from its orders', () {
    Map<String, dynamic> money(int amount) => {'amountMinorUnits': amount, 'currency': 'XOF'};
    final visit = TableVisit.fromJson({
      'id': 'v1',
      'tableId': 't1',
      'tableNumber': 6,
      'partySize': 4,
      'openedAt': '2026-12-31T19:00:00Z',
      'closedAt': '2026-12-31T21:00:00Z',
      'outcome': 'LEFT_UNPAID',
      'closeReason': 'Parti vite',
      'unpaidMinorUnits': 4500,
      'customer': null,
      'orders': <Object>[],
      'dueInCash': money(4500),
      'paid': money(0),
      'cash': [
        {
          'id': 'c1',
          'amount': money(2000),
          'collectedAt': '2026-12-31T20:00:00Z',
          'reversedAt': '2026-12-31T20:05:00Z',
          'reversalReason': 'Erreur',
        },
      ],
    });

    expect(visit.outcome, VisitOutcome.leftUnpaid);
    expect(visit.unpaidAmount, cfa(4500));
    expect(visit.cash.single.isReversed, isTrue);
    expect(visit.customer, isNull);
  });
}
