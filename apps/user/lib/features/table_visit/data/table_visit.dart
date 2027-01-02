import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';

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

  bool get isOpen => closedAt == null;

  bool get waitsForCash => canPay && cashAskedAt != null;

  TableOrder? get toPay => orders.where((order) => order.status == TableOrderStatus.pendingPayment).lastOrNull;

  List<TableOrder> get paidOrders => [
    for (final order in orders)
      if (order.isPaid && !order.status.isClosedWithoutMeal) order,
  ];

  bool get hasReceipt =>
      paidOrders.isNotEmpty &&
      dueInCash.amountMinorUnits == 0 &&
      !orders.any((order) => order.isInProgress && !order.isPaid);
}
