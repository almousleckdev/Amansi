import 'dart:math';

import 'coupon_gift_reason.dart';
import 'personal_coupon_state.dart';

class CustomerCouponDto {
  const CustomerCouponDto({
    required this.id,
    required this.code,
    required this.kind,
    required this.value,
    required this.validUntil,
    required this.state,
    this.maxDiscount,
    this.minimumOrder,
    this.giftReason,
    this.campaignTitle,
  });

  factory CustomerCouponDto.fromJson(Map<String, dynamic> json) => CustomerCouponDto(
    id: json['id'] as String,
    code: json['code'] as String,
    kind: json['kind'] as String,
    value: (json['value'] as num).toInt(),
    maxDiscount: (json['maxDiscount'] as num?)?.toInt(),
    minimumOrder: (json['minimumOrder'] as num?)?.toInt(),
    validUntil: DateTime.parse(json['validUntil'] as String),
    state: PersonalCouponState.parse(json['state'] as String?),
    giftReason: CouponGiftReason.parse(json['giftReason'] as String?),
    campaignTitle: json['campaignTitle'] as String?,
  );

  static const _basisPoints = 10000;

  final String id;
  final String code;
  final String kind;
  final int value;
  final int? maxDiscount;
  final int? minimumOrder;
  final DateTime validUntil;
  final PersonalCouponState state;
  final CouponGiftReason? giftReason;
  final String? campaignTitle;

  bool get isPercentage => kind == 'PERCENTAGE';

  bool get isAvailable => state == PersonalCouponState.available;

  bool coversOrderOf(int subtotal) => isAvailable && subtotal >= (minimumOrder ?? 0);

  int expectedSavingOn(int subtotal) {
    final saving = isPercentage ? subtotal * value ~/ _basisPoints : value;
    return min(min(saving, maxDiscount ?? saving), subtotal);
  }
}
