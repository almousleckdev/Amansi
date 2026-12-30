import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'payment_status.dart';

class OrderPayment {
  const OrderPayment({
    required this.id,
    required this.orderId,
    required this.orderReference,
    required this.status,
    required this.charged,
    required this.share,
    required this.paidAt,
  });

  factory OrderPayment.fromJson(Map<String, dynamic> json, String currency) {
    MoneyDto money(String field) => MoneyDto(amountMinorUnits: (json[field] as num).toInt(), currency: currency);
    return OrderPayment(
      id: json['paymentId'] as String,
      orderId: json['orderId'] as String,
      orderReference: json['orderReference'] as String?,
      status: PaymentStatus.fromApi(json['status'] as String),
      charged: money('charged'),
      share: money('restaurantShare'),
      paidAt: DateTime.parse((json['capturedAt'] ?? json['createdAt']) as String),
    );
  }

  final String id;
  final String orderId;
  final String? orderReference;
  final PaymentStatus status;
  final MoneyDto charged;
  final MoneyDto share;
  final DateTime paidAt;
}
