class RewardPreviewDto {
  const RewardPreviewDto({
    required this.kind,
    required this.value,
    required this.validDays,
    this.maxDiscountMinorUnits,
    this.minimumOrderMinorUnits,
  });

  factory RewardPreviewDto.fromJson(Map<String, dynamic> json) => RewardPreviewDto(
    kind: json['kind'] as String,
    value: (json['value'] as num).toInt(),
    maxDiscountMinorUnits: (json['maxDiscountMinorUnits'] as num?)?.toInt(),
    minimumOrderMinorUnits: (json['minimumOrderMinorUnits'] as num?)?.toInt(),
    validDays: (json['validDays'] as num).toInt(),
  );

  static RewardPreviewDto? tryFromJson(Object? json) =>
      json == null ? null : RewardPreviewDto.fromJson(json as Map<String, dynamic>);

  final String kind;
  final int value;
  final int? maxDiscountMinorUnits;
  final int? minimumOrderMinorUnits;
  final int validDays;

  bool get isPercentage => kind == 'PERCENTAGE';
}
