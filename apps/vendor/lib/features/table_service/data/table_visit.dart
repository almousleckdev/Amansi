import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';

import '../../orders/data/order_customer.dart';
import 'cash_collection.dart';
import 'room_table_state.dart';
import 'table_gift.dart';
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
    this.cashAskedAt,
    this.payingInApp = false,
    this.people = const [],
    this.waiting = const [],
    this.call,
    this.gifts = const [],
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
    cashAskedAt: switch (json['cashAskedAt']) {
      final String value => DateTime.parse(value),
      _ => null,
    },
    payingInApp: json['payingInApp'] as bool? ?? false,
    people: TablePerson.listFromJson(json['people']),
    waiting: WaitingPerson.listFromJson(json['waiting']),
    call: TableCall.maybeFromJson(json['call']),
    gifts: [
      for (final gift in json['gifts'] as List<dynamic>? ?? const []) TableGift.fromJson(gift as Map<String, dynamic>),
    ],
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
  final DateTime? cashAskedAt;
  final bool payingInApp;
  final List<TablePerson> people;
  final List<WaitingPerson> waiting;
  final TableCall? call;
  final List<TableGift> gifts;
  final OrderCustomer? customer;
  final List<TableOrder> orders;
  final MoneyDto dueInCash;
  final MoneyDto paid;
  final List<CashCollection> cash;

  bool get isOpen => closedAt == null;

  bool get isShared => people.length > 1;

  TableCall? get openCall => isOpen && (call?.isOpen ?? false) ? call : null;

  List<TablePerson> get peopleWhoOwe => [
    for (final person in people)
      if (person.owes) person,
  ];

  TablePerson? personOf(String? id) => people.where((person) => person.id == id).firstOrNull;

  bool canRemove(TablePerson person) =>
      person.isPresent && !person.owes && !orders.any((order) => order.orderedBy == person.id && order.isInProgress);

  bool get _waitsToPayCash => cashAskedAt != null || people.any((person) => person.waitsForCash);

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
    if (_has((status) => status == TableOrderStatus.placed)) return RoomTableState.toConfirm;
    if (payingInApp) return RoomTableState.payingInApp;
    if (isOpen && owesCash && _waitsToPayCash) return RoomTableState.wantsToPayCash;
    if (_has((status) => status.isInKitchen)) return RoomTableState.cooking;
    return owesCash ? RoomTableState.toCollect : RoomTableState.readyToFree;
  }

  bool _has(bool Function(TableOrderStatus status) matches) => orders.any((order) => matches(order.status));
}
