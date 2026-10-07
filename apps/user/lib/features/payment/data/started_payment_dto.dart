import '../../../core/money/money_dto.dart';
import 'payment_status.dart';

class StartedPaymentDto {
  const StartedPaymentDto({
    required this.paymentId,
    required this.status,
    required this.amount,
    required this.clientSecret,
    this.publishableKey,
  });

  factory StartedPaymentDto.fromJson(Map<String, dynamic> json) => StartedPaymentDto(
        paymentId: json['paymentId'] as String,
        status: PaymentStatus.parse(json['status'] as String),
        amount: MoneyDto.fromJson(json['amount'] as Map<String, dynamic>),
        clientSecret: json['clientSecret'] as String,
        publishableKey: json['publishableKey'] as String?,
      );

  final String paymentId;
  final PaymentStatus status;
  final MoneyDto amount;
  final String clientSecret;
  final String? publishableKey;
}
