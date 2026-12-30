import 'payment_status.dart';

enum PaymentFilter {
  all([]),
  paid([PaymentStatus.captured]),
  refunded([PaymentStatus.refunded, PaymentStatus.refundPending, PaymentStatus.refundFailed]);

  const PaymentFilter(this.statuses);

  final List<PaymentStatus> statuses;
}
