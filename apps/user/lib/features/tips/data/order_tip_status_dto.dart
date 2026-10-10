import 'tip_dto.dart';

class OrderTipStatusDto {
  const OrderTipStatusDto({
    required this.canTip,
    required this.minAmountMinorUnits,
    required this.maxAmountMinorUnits,
    required this.currency,
    this.reason,
    this.expiresAt,
    this.tip,
  });

  factory OrderTipStatusDto.fromJson(Map<String, dynamic> json) => OrderTipStatusDto(
    canTip: json['canTip'] as bool,
    reason: json['reason'] as String?,
    expiresAt: json['expiresAt'] == null ? null : DateTime.parse(json['expiresAt'] as String),
    tip: json['tip'] == null ? null : TipDto.fromJson(json['tip'] as Map<String, dynamic>),
    minAmountMinorUnits: (json['minAmountMinorUnits'] as num).toInt(),
    maxAmountMinorUnits: (json['maxAmountMinorUnits'] as num).toInt(),
    currency: json['currency'] as String,
  );

  final bool canTip;
  final String? reason;
  final DateTime? expiresAt;
  final TipDto? tip;
  final int minAmountMinorUnits;
  final int maxAmountMinorUnits;
  final String currency;

  bool get alreadyTipped => tip != null && tip!.status.apiValue == 'CAPTURED';
}
