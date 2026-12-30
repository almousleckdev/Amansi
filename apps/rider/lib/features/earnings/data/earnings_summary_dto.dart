import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class EarningsSummaryDto {
  const EarningsSummaryDto({
    required this.deliveries,
    required this.earning,
    required this.tips,
    required this.available,
    required this.pending,
    required this.paidOut,
    required this.minimumWithdrawal,
  });

  factory EarningsSummaryDto.fromJson(Map<String, dynamic> json) => EarningsSummaryDto(
    deliveries: (json['deliveries'] as num).toInt(),
    earning: MoneyDto.fromJson(json['earning'] as Map<String, dynamic>),
    tips: json['tips'] == null
        ? const MoneyDto(amountMinorUnits: 0, currency: 'XOF')
        : MoneyDto.fromJson(json['tips'] as Map<String, dynamic>),
    available: MoneyDto.fromJson(json['available'] as Map<String, dynamic>),
    pending: MoneyDto.fromJson(json['pending'] as Map<String, dynamic>),
    paidOut: MoneyDto.fromJson(json['paidOut'] as Map<String, dynamic>),
    minimumWithdrawal: MoneyDto.fromJson(json['minimumWithdrawal'] as Map<String, dynamic>),
  );

  final int deliveries;
  final MoneyDto earning;
  final MoneyDto tips;
  final MoneyDto available;
  final MoneyDto pending;
  final MoneyDto paidOut;
  final MoneyDto minimumWithdrawal;
}
