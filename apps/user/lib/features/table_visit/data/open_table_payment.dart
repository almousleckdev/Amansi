import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class OpenTablePayment {
  const OpenTablePayment({
    required this.id,
    required this.amount,
    required this.deadline,
    this.isMine = true,
    this.payerId,
  });

  static OpenTablePayment? maybeFromJson(Object? json) => json is Map<String, dynamic>
      ? OpenTablePayment(
          id: json['id'] as String,
          amount: MoneyDto.fromJson(json['amount'] as Map<String, dynamic>),
          deadline: DateTime.parse(json['deadline'] as String),
          isMine: json['mine'] as bool? ?? true,
          payerId: json['payer'] as String?,
        )
      : null;

  final String id;
  final MoneyDto amount;
  final DateTime deadline;
  final bool isMine;
  final String? payerId;
}
