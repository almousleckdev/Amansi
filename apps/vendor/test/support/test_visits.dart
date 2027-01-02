import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:vendor_app/features/orders/data/order_customer.dart';
import 'package:vendor_app/features/table_service/data/cash_collection.dart';
import 'package:vendor_app/features/table_service/data/table_gift.dart';
import 'package:vendor_app/features/table_service/data/table_visit.dart';
import 'package:vendor_app/features/table_service/data/visit_outcome.dart';

import 'test_bookings.dart';
import 'test_orders.dart';

TableVisit testVisit(
  int number, {
  List<TableOrder> orders = const [],
  int? due,
  int? paid,
  List<CashCollection> cash = const [],
  VisitOutcome? outcome,
  String? closeReason,
  int unpaid = 0,
  bool cashAsked = false,
  bool payingInApp = false,
  List<TablePerson> people = const [],
  List<WaitingPerson> waiting = const [],
  TableCall? call,
  List<TableGift> gifts = const [],
}) {
  int sum(bool Function(TableOrder order) counts) =>
      orders.where(counts).fold(0, (total, order) => total + order.total.amountMinorUnits);
  return TableVisit(
    id: 'visit$number',
    tableId: testTable(number).id,
    tableNumber: number,
    partySize: 2,
    openedAt: noon.subtract(const Duration(minutes: 30)),
    customer: const OrderCustomer(name: 'Awa Traoré'),
    orders: orders,
    gifts: gifts,
    dueInCash: cfa(
      due ?? sum((order) => !order.isPaid && (order.status.isInKitchen || order.status == TableOrderStatus.served)),
    ),
    paid: cfa(paid ?? sum((order) => order.isPaid)),
    cash: cash,
    closedAt: outcome == null ? null : noon,
    outcome: outcome,
    closeReason: closeReason,
    unpaid: unpaid,
    cashAskedAt: cashAsked ? noon : null,
    payingInApp: payingInApp,
    people: people,
    waiting: waiting,
    call: call,
  );
}
