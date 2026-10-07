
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
