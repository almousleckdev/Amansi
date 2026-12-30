import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'subscription_payment.dart';
import 'subscription_status.dart';

class Subscription {
  const Subscription({
    required this.monthlyFee,
    required this.status,
    required this.dueAt,
    required this.graceEndsAt,
    required this.payments,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    final terms = json['subscription'] as Map<String, dynamic>;
    return Subscription(
      monthlyFee: MoneyDto(
        amountMinorUnits: (terms['monthlyFee'] as num).toInt(),
        currency: terms['currency'] as String,
      ),
      status: SubscriptionStatus.fromApi(terms['status'] as String),
      dueAt: DateTime.parse(terms['dueAt'] as String),
      graceEndsAt: DateTime.parse(terms['graceEndsAt'] as String),
      payments: [
        for (final payment in json['payments'] as List<dynamic>)
          SubscriptionPayment.fromJson(payment as Map<String, dynamic>),
      ],
    );
  }

  final MoneyDto monthlyFee;
  final SubscriptionStatus status;
  final DateTime dueAt;
  final DateTime graceEndsAt;
  final List<SubscriptionPayment> payments;
}
