import '../../../core/money/money_dto.dart';

enum PaymentStatus {
  pending('PENDING'),
  captured('CAPTURED'),
  failed('FAILED'),
  refundPending('REFUND_PENDING'),
  refunded('REFUNDED'),
  refundFailed('REFUND_FAILED');

  const PaymentStatus(this.apiValue);

  final String apiValue;

  static PaymentStatus parse(String value) => values.firstWhere((status) => status.apiValue == value);
}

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
