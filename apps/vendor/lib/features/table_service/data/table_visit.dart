import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';

import '../../orders/data/order_customer.dart';
import 'cash_collection.dart';
import 'room_table_state.dart';
import 'visit_outcome.dart';

class TableVisit {
  const TableVisit({
    required this.id,
    required this.tableId,
    required this.tableNumber,
    required this.partySize,
    required this.openedAt,
    required this.orders,
    required this.dueInCash,
    required this.paid,
    required this.cash,
    this.customer,
    this.closedAt,
    this.outcome,
    this.closeReason,
    this.unpaid = 0,
  });

  factory TableVisit.fromJson(Map<String, dynamic> json) => TableVisit(
    id: json['id'] as String,
    tableId: json['tableId'] as String,
    tableNumber: (json['tableNumber'] as num).toInt(),
    partySize: (json['partySize'] as num).toInt(),
    openedAt: DateTime.parse(json['openedAt'] as String),
    closedAt: switch (json['closedAt']) {
      final String value => DateTime.parse(value),
      _ => null,
    },
    outcome: VisitOutcome.parse(json['outcome'] as String?),
    closeReason: json['closeReason'] as String?,
    unpaid: (json['unpaidMinorUnits'] as num).toInt(),
    customer: OrderCustomer.maybeFromJson(json['customer']),
    orders: TableOrder.listFromJson(json['orders']),
    dueInCash: MoneyDto.fromJson(json['dueInCash'] as Map<String, dynamic>),
    paid: MoneyDto.fromJson(json['paid'] as Map<String, dynamic>),
    cash: [
      for (final collection in json['cash'] as List<dynamic>)
        CashCollection.fromJson(collection as Map<String, dynamic>),
    ],
  );

  final String id;
  final String tableId;
  final int tableNumber;
  final int partySize;
  final DateTime openedAt;
  final DateTime? closedAt;
  final VisitOutcome? outcome;
  final String? closeReason;
  final int unpaid;
  final OrderCustomer? customer;
  final List<TableOrder> orders;
  final MoneyDto dueInCash;
  final MoneyDto paid;
  final List<CashCollection> cash;

  bool get isOpen => closedAt == null;

  bool get owesCash => dueInCash.amountMinorUnits > 0;

  bool get hasOrderInProgress => orders.any((order) => order.isInProgress);

  MoneyDto get unpaidAmount => MoneyDto(amountMinorUnits: unpaid, currency: dueInCash.currency);

  MoneyDto get toConfirm => MoneyDto(
    amountMinorUnits: orders
        .where((order) => order.status == TableOrderStatus.placed)
        .fold(0, (sum, order) => sum + order.total.amountMinorUnits),
    currency: dueInCash.currency,
  );

  RoomTableState get state {
    if (!isOpen) return RoomTableState.free;
    if (_has((status) => status == TableOrderStatus.placed)) return RoomTableState.toConfirm;
    if (_has((status) => status.isInKitchen)) return RoomTableState.cooking;
    return owesCash ? RoomTableState.toCollect : RoomTableState.readyToFree;
  }

  bool _has(bool Function(TableOrderStatus status) matches) => orders.any((order) => matches(order.status));
}
