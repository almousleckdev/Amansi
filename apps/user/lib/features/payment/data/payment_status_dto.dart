import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'payment_status.dart';

class PaymentStatusDto {
  const PaymentStatusDto({required this.paymentId, required this.status, required this.amount});

  factory PaymentStatusDto.fromJson(Map<String, dynamic> json) => PaymentStatusDto(
    paymentId: json['paymentId'] as String,
    status: PaymentStatus.parse(json['status'] as String),
    amount: MoneyDto.fromJson(json['amount'] as Map<String, dynamic>),
  );

  final String paymentId;
  final PaymentStatus status;
  final MoneyDto amount;
}
