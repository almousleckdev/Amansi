import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'tip_status.dart';

class TipDto {
  const TipDto({
    required this.id,
    required this.orderId,
    required this.orderReference,
    required this.businessName,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.capturedAt,
  });

  factory TipDto.fromJson(Map<String, dynamic> json) => TipDto(
    id: json['id'] as String,
    orderId: json['orderId'] as String,
    orderReference: json['orderReference'] as String,
    businessName: json['businessName'] as String,
    amount: MoneyDto.fromJson(json['amount'] as Map<String, dynamic>),
    status: TipStatus.parse(json['status'] as String),
    capturedAt: json['capturedAt'] == null ? null : DateTime.parse(json['capturedAt'] as String),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  final String id;
  final String orderId;
  final String orderReference;
  final String businessName;
  final MoneyDto amount;
  final TipStatus status;
  final DateTime? capturedAt;
  final DateTime createdAt;
}
