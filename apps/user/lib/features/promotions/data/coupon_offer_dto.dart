class CouponOfferDto {
  const CouponOfferDto({
    required this.code,
    required this.target,
    required this.kind,
    required this.value,
    required this.restaurantOnly,
    required this.validUntil,
    this.description,
    this.maxDiscount,
    this.minimumOrder,
  });

  factory CouponOfferDto.fromJson(Map<String, dynamic> json) => CouponOfferDto(
        code: json['code'] as String,
        description: json['description'] as String?,
        target: json['target'] as String,
        kind: json['kind'] as String,
        value: (json['value'] as num).toInt(),
        maxDiscount: (json['maxDiscount'] as num?)?.toInt(),
        minimumOrder: (json['minimumOrder'] as num?)?.toInt(),
        restaurantOnly: json['restaurantOnly'] as bool,
        validUntil: DateTime.parse(json['validUntil'] as String),
      );

  final String code;
  final String? description;
  final String target;
  final String kind;
  final int value;
  final int? maxDiscount;
  final int? minimumOrder;
  final bool restaurantOnly;
  final DateTime validUntil;

  bool get isPercentage => kind == 'PERCENTAGE';

  bool get isFreeDelivery => target == 'DELIVERY_FEE' && isPercentage && value == 10000;
}
