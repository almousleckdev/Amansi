import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';

import '../application/table_share.dart';
import 'open_table_payment.dart';
import 'visited_restaurant.dart';

class TableVisit {
  const TableVisit({
    required this.id,
    required this.tableNumber,
    required this.partySize,
    required this.openedAt,
    required this.restaurant,
    required this.orders,
    required this.dueInCash,
    required this.paid,
    this.closedAt,
    this.canPay = false,
    this.openPayment,
    this.cashAskedAt,
    this.people = const [],
    this.waiting = const [],
    this.call,
  });

  factory TableVisit.fromJson(Map<String, dynamic> json) => TableVisit(
    id: json['id'] as String,
    tableNumber: (json['tableNumber'] as num).toInt(),
    partySize: (json['partySize'] as num).toInt(),
    openedAt: DateTime.parse(json['openedAt'] as String),
    closedAt: switch (json['closedAt']) {
      final String value => DateTime.parse(value),
      _ => null,
    },
    restaurant: VisitedRestaurant.fromJson(json['restaurant'] as Map<String, dynamic>),
    orders: TableOrder.listFromJson(json['orders']),
    dueInCash: MoneyDto.fromJson(json['dueInCash'] as Map<String, dynamic>),
    paid: MoneyDto.fromJson(json['paid'] as Map<String, dynamic>),
    canPay: json['canPay'] as bool? ?? false,
    openPayment: OpenTablePayment.maybeFromJson(json['openPayment']),
    cashAskedAt: switch (json['cashAskedAt']) {
      final String value => DateTime.parse(value),
      _ => null,
    },
    people: TablePerson.listFromJson(json['people']),
    waiting: WaitingPerson.listFromJson(json['waiting']),
    call: TableCall.maybeFromJson(json['call']),
  );

  final String id;
  final int tableNumber;
  final int partySize;
  final DateTime openedAt;
  final DateTime? closedAt;
  final VisitedRestaurant restaurant;
  final List<TableOrder> orders;
  final MoneyDto dueInCash;
  final MoneyDto paid;
  final bool canPay;
  final OpenTablePayment? openPayment;
  final DateTime? cashAskedAt;
  final List<TablePerson> people;
  final List<WaitingPerson> waiting;
  final TableCall? call;

  bool get isOpen => closedAt == null;

  TablePerson? get me => people.where((person) => person.isMe).firstOrNull;

  bool get isShared => people.length > 1;

  TablePerson? personOf(String? id) => people.where((person) => person.id == id).firstOrNull;

  bool isMine(TableOrder order) => me == null || order.orderedBy == me?.id;

  Iterable<TableOrder> get myOrders => orders.where(isMine);

  MoneyDto get myDue => me?.dueInCash ?? dueInCash;

  bool get _friendsOwe => dueInCash.amountMinorUnits > myDue.amountMinorUnits;

  List<TableShare> get shares => [
    if (_friendsOwe && myDue.amountMinorUnits > 0)
      TableShare(amount: myDue, wholeTable: false, canPay: me?.canPay ?? false),
    if (dueInCash.amountMinorUnits > 0) TableShare(amount: dueInCash, wholeTable: true, canPay: canPay),
  ];

  List<TablePerson> get friendsWhoOwe => [
    for (final person in people)
      if (!person.isMe && person.owes) person,
  ];

  bool get isPaidByAFriend => !(openPayment?.isMine ?? true);

  TableShare? get cashShare => shares
      .where((share) => share.canPay && (share.wholeTable ? cashAskedAt != null : me?.cashAskedAt != null))
      .lastOrNull;

  bool get waitsForCash => cashShare != null;

  bool get canPayNow => shares.any((share) => share.canPay) && !waitsForCash && !isPaidByAFriend;

  bool get canLeave =>
      isOpen &&
      isShared &&
      (me?.isPresent ?? false) &&
      !(me?.owes ?? true) &&
      !myOrders.any((order) => order.isInProgress);

  TableOrder? get toPay => myOrders.where((order) => order.status == TableOrderStatus.pendingPayment).lastOrNull;

  List<TableOrder> get ordersIPaid => [
    for (final order in orders)
      if (order.isPaid && !order.status.isClosedWithoutMeal && _isPaidByMe(order)) order,
  ];

  MoneyDto get paidByMe => ordersIPaid.fold(MoneyDto.zero(paid.currency), (sum, order) => sum + order.total);

  bool get hasReceipt =>
      ordersIPaid.isNotEmpty &&
      myDue.amountMinorUnits == 0 &&
      !myOrders.any((order) => order.isInProgress && !order.isPaid);

  bool _isPaidByMe(TableOrder order) => me == null || (order.paidBy ?? order.orderedBy) == me?.id;
}
