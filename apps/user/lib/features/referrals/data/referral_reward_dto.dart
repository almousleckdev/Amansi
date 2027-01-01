import '../../promotions/data/personal_coupon_state.dart';

class ReferralRewardDto {
  const ReferralRewardDto({
    required this.id,
    required this.referralId,
    required this.side,
    required this.state,
    required this.kind,
    required this.value,
    required this.issuedAt,
    this.code,
    this.maxDiscountMinorUnits,
    this.minimumOrderMinorUnits,
    this.validUntil,
  });

  factory ReferralRewardDto.fromJson(Map<String, dynamic> json) => ReferralRewardDto(
    id: json['id'] as String,
    referralId: json['referralId'] as String,
    side: json['side'] as String,
    code: json['code'] as String?,
    state: PersonalCouponState.parse(json['state'] as String?),
    kind: (json['kind'] as String?) ?? 'FIXED',
    value: (json['value'] as num).toInt(),
    maxDiscountMinorUnits: (json['maxDiscountMinorUnits'] as num?)?.toInt(),
    minimumOrderMinorUnits: (json['minimumOrderMinorUnits'] as num?)?.toInt(),
    validUntil: json['validUntil'] == null ? null : DateTime.parse(json['validUntil'] as String),
    issuedAt: DateTime.parse(json['issuedAt'] as String),
  );

  static ReferralRewardDto? tryFromJson(Object? json) =>
      json == null ? null : ReferralRewardDto.fromJson(json as Map<String, dynamic>);

  final String id;
  final String referralId;
  final String side;
  final String? code;
  final PersonalCouponState state;
  final String kind;
  final int value;
  final int? maxDiscountMinorUnits;
  final int? minimumOrderMinorUnits;
  final DateTime? validUntil;
  final DateTime issuedAt;

  bool get isPercentage => kind == 'PERCENTAGE';
  bool get earnedAsInviter => side == 'INVITER';
}
