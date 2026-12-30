import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class SubscriptionPayment {
  const SubscriptionPayment({
    required this.id,
    required this.months,
    required this.amount,
    required this.periodStart,
    required this.periodEnd,
    required this.paidAt,
    required this.reference,
  });

  factory SubscriptionPayment.fromJson(Map<String, dynamic> json) => SubscriptionPayment(
    id: json['id'] as String,
    months: (json['months'] as num).toInt(),
    amount: MoneyDto(amountMinorUnits: (json['amount'] as num).toInt(), currency: json['currency'] as String),
    periodStart: DateTime.parse(json['periodStart'] as String),
    periodEnd: DateTime.parse(json['periodEnd'] as String),
    paidAt: DateTime.parse(json['paidAt'] as String),
    reference: json['reference'] as String,
  );

  final String id;
  final int months;
  final MoneyDto amount;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime paidAt;
  final String reference;
}
