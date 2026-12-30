import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'tip_status.dart';

class StartedTipDto {
  const StartedTipDto({
    required this.tipId,
    required this.status,
    required this.amount,
    required this.clientSecret,
    this.publishableKey,
  });

  factory StartedTipDto.fromJson(Map<String, dynamic> json) => StartedTipDto(
    tipId: json['tipId'] as String,
    status: TipStatus.parse(json['status'] as String),
    amount: MoneyDto.fromJson(json['amount'] as Map<String, dynamic>),
    clientSecret: json['clientSecret'] as String,
    publishableKey: json['publishableKey'] as String?,
  );

  final String tipId;
  final TipStatus status;
  final MoneyDto amount;
  final String clientSecret;
  final String? publishableKey;
}
