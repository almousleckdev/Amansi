import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class CashCollection {
  const CashCollection({
    required this.id,
    required this.amount,
    required this.collectedAt,
    this.reversedAt,
    this.reversalReason,
  });

  factory CashCollection.fromJson(Map<String, dynamic> json) => CashCollection(
    id: json['id'] as String,
    amount: MoneyDto.fromJson(json['amount'] as Map<String, dynamic>),
    collectedAt: DateTime.parse(json['collectedAt'] as String),
    reversedAt: switch (json['reversedAt']) {
      final String value => DateTime.parse(value),
      _ => null,
    },
    reversalReason: json['reversalReason'] as String?,
  );

  final String id;
  final MoneyDto amount;
  final DateTime collectedAt;
  final DateTime? reversedAt;
  final String? reversalReason;

  bool get isReversed => reversedAt != null;
}
