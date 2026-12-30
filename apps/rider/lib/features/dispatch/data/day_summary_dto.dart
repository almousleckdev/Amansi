import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class DaySummaryDto {
  const DaySummaryDto({required this.deliveries, required this.earning, required this.onlineSeconds});

  factory DaySummaryDto.fromJson(Map<String, dynamic> json) => DaySummaryDto(
    deliveries: (json['deliveries'] as num).toInt(),
    earning: MoneyDto.fromJson(json['earning'] as Map<String, dynamic>),
    onlineSeconds: (json['onlineSeconds'] as num).toInt(),
  );

  final int deliveries;
  final MoneyDto earning;
  final int onlineSeconds;

  Duration get online => Duration(seconds: onlineSeconds);
}
