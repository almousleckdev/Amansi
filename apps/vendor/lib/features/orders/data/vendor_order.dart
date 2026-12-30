import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'order_line.dart';
import 'order_status.dart';

class VendorOrder {
  const VendorOrder({
    required this.id,
    required this.reference,
    required this.status,
    required this.locationName,
    required this.lines,
    required this.subtotal,
    required this.placedAt,
    this.expediteRequested = false,
    this.statusReason,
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
    final note = ((json['delivery'] as Map<String, dynamic>)['note'] as String?)?.trim();
    return VendorOrder(
      id: json['id'] as String,
      reference: json['reference'] as String,
      status: OrderStatus.fromApi(json['status'] as String),
      statusReason: json['statusReason'] as String?,
      locationName: (json['location'] as Map<String, dynamic>)['name'] as String,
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

  static const _shortCodeLength = 4;

  final String id;
  final String reference;
  final OrderStatus status;
  final String? statusReason;
  final String locationName;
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
  final DateTime? respondBy;
  final int? preparationMinutes;
  final bool expediteRequested;

  String get shortCode =>
      reference.length <= _shortCodeLength ? reference : reference.substring(reference.length - _shortCodeLength);

  DateTime get receivedAt => paidAt ?? placedAt;

  DateTime? get closedAt => deliveredAt ?? rejectedAt ?? cancelledAt;

  DateTime? get expectedReadyAt {
    final accepted = acceptedAt;
    final minutes = preparationMinutes;
    return accepted == null || minutes == null ? null : accepted.add(Duration(minutes: minutes));
  }
}
