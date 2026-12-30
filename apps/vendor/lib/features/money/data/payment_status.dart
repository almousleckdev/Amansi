enum PaymentStatus {
  captured('CAPTURED'),
  refundPending('REFUND_PENDING'),
  refundFailed('REFUND_FAILED'),
  refunded('REFUNDED');

  const PaymentStatus(this.apiName);

  factory PaymentStatus.fromApi(String name) => values.firstWhere(
    (status) => status.apiName == name,
    orElse: () => throw FormatException('unknown payment status', name),
  );

  final String apiName;
}
