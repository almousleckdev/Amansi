import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class PaymentTotals {
  const PaymentTotals({
    required this.collected,
    required this.collectedCount,
    required this.refunded,
    required this.refundedCount,
    required this.inProgress,
  });

  factory PaymentTotals.fromJson(Map<String, dynamic> json, String currency) {
    int number(String field) => (json[field] as num).toInt();
    return PaymentTotals(
      collected: MoneyDto(amountMinorUnits: number('collectedAmount'), currency: currency),
      collectedCount: number('collectedCount'),
      refunded: MoneyDto(amountMinorUnits: number('refundedAmount'), currency: currency),
      refundedCount: number('refundedCount'),
      inProgress: number('refundsPending') + number('refundsFailed'),
    );
  }

  final MoneyDto collected;
  final int collectedCount;
  final MoneyDto refunded;
  final int refundedCount;
  final int inProgress;
}
