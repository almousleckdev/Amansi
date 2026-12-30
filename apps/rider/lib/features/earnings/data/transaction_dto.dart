import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'transaction_kind.dart';
import 'withdrawal_status.dart';

class TransactionDto {
  const TransactionDto({
    required this.id,
    required this.kind,
    required this.reference,
    required this.amount,
    required this.withdrawalStatus,
    required this.occurredAt,
  });

  factory TransactionDto.fromJson(Map<String, dynamic> json) => TransactionDto(
    id: json['id'] as String,
    kind: TransactionKind.parse(json['kind'] as String),
    reference: json['reference'] as String,
    amount: MoneyDto.fromJson(json['amount'] as Map<String, dynamic>),
    withdrawalStatus: json['withdrawalStatus'] == null
        ? null
        : WithdrawalStatus.parse(json['withdrawalStatus'] as String),
    occurredAt: DateTime.parse(json['occurredAt'] as String),
  );

  final String id;
  final TransactionKind kind;
  final String reference;
  final MoneyDto amount;
  final WithdrawalStatus? withdrawalStatus;
  final DateTime occurredAt;

  bool get isCredit => kind == TransactionKind.earning || kind == TransactionKind.tip;
}
