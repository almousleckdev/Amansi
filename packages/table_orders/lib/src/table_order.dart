import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'table_dish.dart';
import 'table_order_status.dart';
import 'table_payment.dart';

class TableOrder {
  const TableOrder({
    required this.id,
    required this.reference,
    required this.status,
    required this.payment,
    required this.total,
    required this.dishes,
    required this.placedAt,
    this.paidAt,
    this.acceptedAt,
    this.servedAt,
    this.unanswered = false,
    this.reason,
    this.refundable = false,
    this.paymentDeadline,
    this.answerDeadline,
    this.orderedBy,
    this.paidBy,
  });

  factory TableOrder.fromJson(Map<String, dynamic> json) {
    DateTime? time(String field) => switch (json[field]) {
      final String value => DateTime.parse(value),
      _ => null,
    };
    return TableOrder(
      id: json['id'] as String,
      reference: json['reference'] as String,
      status: TableOrderStatus.parse(json['status'] as String),
      payment: TablePayment.parse(json['payment'] as String),
      total: MoneyDto.fromJson(json['total'] as Map<String, dynamic>),
      dishes: [for (final line in json['lines'] as List<dynamic>) TableDish.fromJson(line as Map<String, dynamic>)],
      placedAt: DateTime.parse(json['placedAt'] as String),
      paidAt: time('paidAt'),
      acceptedAt: time('acceptedAt'),
      servedAt: time('servedAt'),
      unanswered: json['cancelReason'] == _noAnswer,
      reason: json['statusReason'] as String?,
      refundable: json['refundable'] as bool,
      paymentDeadline: time('paymentDeadline'),
      answerDeadline: time('answerDeadline'),
      orderedBy: json['orderedBy'] as String?,
      paidBy: json['paidBy'] as String?,
    );
  }

  static const _noAnswer = 'VENDOR_NO_RESPONSE';

  static List<TableOrder> listFromJson(Object? json) => [
    for (final order in json as List<dynamic>) TableOrder.fromJson(order as Map<String, dynamic>),
  ];

  final String id;
  final String reference;
  final TableOrderStatus status;
  final TablePayment payment;
  final MoneyDto total;
  final List<TableDish> dishes;
  final DateTime placedAt;
  final DateTime? paidAt;
  final DateTime? acceptedAt;
  final DateTime? servedAt;
  final bool unanswered;
  final String? reason;
  final bool refundable;
  final DateTime? paymentDeadline;
  final DateTime? answerDeadline;
  final String? orderedBy;
  final String? paidBy;

  bool get isPaid => paidAt != null;

  bool get isInProgress => status == TableOrderStatus.placed || status.isInKitchen;

  DateTime get receivedAt => payment == TablePayment.app ? paidAt ?? placedAt : placedAt;

  int get dishCount => dishes.fold(0, (count, dish) => count + dish.quantity);
}
