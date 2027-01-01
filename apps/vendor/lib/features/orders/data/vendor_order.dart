import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'board_order.dart';
import 'order_customer.dart';
import 'order_stage.dart';
import 'order_line.dart';
import 'order_recipient.dart';
import 'order_status.dart';
import 'short_order_code.dart';

class VendorOrder implements BoardOrder {
  const VendorOrder({
    required this.id,
    required this.reference,
    required this.status,
    required this.locationName,
    required this.recipient,
    required this.lines,
    required this.subtotal,
    required this.placedAt,
    this.expediteRequested = false,
    this.statusReason,
    this.customer,
    this.note,
    this.paidAt,
    this.acceptedAt,
    this.preparingAt,
    this.readyAt,
    this.deliveredAt,
    this.rejectedAt,
    this.cancelledAt,
    this.respondBy,
    this.preparationMinutes,
  });

  factory VendorOrder.fromJson(Map<String, dynamic> json) {
    DateTime? time(String field) => switch (json[field]) {
      final String value => DateTime.parse(value),
      _ => null,
    };
    final delivery = json['delivery'] as Map<String, dynamic>;
    final note = (delivery['note'] as String?)?.trim();
    return VendorOrder(
      id: json['id'] as String,
      reference: json['reference'] as String,
      status: OrderStatus.fromApi(json['status'] as String),
      statusReason: json['statusReason'] as String?,
      locationName: (json['location'] as Map<String, dynamic>)['name'] as String,
      customer: OrderCustomer.maybeFromJson(json['customer']),
      recipient: OrderRecipient.fromJson(delivery),
      note: note == null || note.isEmpty ? null : note,
      lines: [for (final line in json['lines'] as List<dynamic>) OrderLine.fromJson(line as Map<String, dynamic>)],
      subtotal: MoneyDto.fromJson(json['subtotal'] as Map<String, dynamic>),
      placedAt: DateTime.parse(json['placedAt'] as String),
      paidAt: time('paidAt'),
      acceptedAt: time('acceptedAt'),
      preparingAt: time('preparingAt'),
      readyAt: time('readyAt'),
      deliveredAt: time('deliveredAt'),
      rejectedAt: time('rejectedAt'),
      cancelledAt: time('cancelledAt'),
      respondBy: time('respondBy'),
      preparationMinutes: (json['preparationMinutes'] as num?)?.toInt(),
      expediteRequested: json['expediteRequestedAt'] != null,
    );
  }

  @override
  final String id;
  final String reference;
  final OrderStatus status;
  final String? statusReason;
  @override
  final String locationName;
  final OrderCustomer? customer;
  final OrderRecipient recipient;
  final String? note;
  final List<OrderLine> lines;
  final MoneyDto subtotal;
  final DateTime placedAt;
  final DateTime? paidAt;
  final DateTime? acceptedAt;
  final DateTime? preparingAt;
  final DateTime? readyAt;
  final DateTime? deliveredAt;
  final DateTime? rejectedAt;
  final DateTime? cancelledAt;
  @override
  final DateTime? respondBy;
  final int? preparationMinutes;
  final bool expediteRequested;

  String get shortCode => shortOrderCode(reference);

  int get dishCount => lines.fold(0, (count, line) => count + line.quantity);

  @override
  DateTime get receivedAt => paidAt ?? placedAt;

  @override
  OrderStage? get stage => switch (status) {
    OrderStatus.placed => OrderStage.waiting,
    OrderStatus.accepted || OrderStatus.preparing => OrderStage.kitchen,
    OrderStatus.readyForPickup => OrderStage.ready,
    _ => null,
  };

  @override
  DateTime get neededAt => switch (stage) {
    OrderStage.kitchen => expectedReadyAt ?? receivedAt,
    OrderStage.ready => readyAt ?? receivedAt,
    _ => receivedAt,
  };

  DateTime? get closedAt => deliveredAt ?? rejectedAt ?? cancelledAt;

  DateTime? get expectedReadyAt {
    final accepted = acceptedAt;
    final minutes = preparationMinutes;
    return accepted == null || minutes == null ? null : accepted.add(Duration(minutes: minutes));
  }
}
