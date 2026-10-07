class PricingRulesDto {
  const PricingRulesDto({
    required this.minimumOrder,
    required this.tiers,
    required this.rampFromMeters,
    required this.rampFeeAtStart,
    required this.rampFeeAtEnd,
    required this.maxDeliveryMeters,
  });

  factory PricingRulesDto.fromJson(Map<String, dynamic> json) {
    final ramp = json['ramp'] as Map<String, dynamic>;
    return PricingRulesDto(
      minimumOrder: (json['minimumOrder'] as num).toInt(),
      tiers: [
        for (final tier in json['tiers'] as List)
          (
            untilMeters: ((tier as Map<String, dynamic>)['untilMetersExclusive'] as num).toInt(),
            fee: (tier['fee'] as num).toInt(),
          ),
      ],
      rampFromMeters: (ramp['fromMeters'] as num).toInt(),
      rampFeeAtStart: (ramp['feeAtStart'] as num).toInt(),
      rampFeeAtEnd: (ramp['feeAtEnd'] as num).toInt(),
      maxDeliveryMeters: (json['maxDeliveryMetersExclusive'] as num).toInt(),
    );
  }

  static const roadFactor = 1.4;

  final int minimumOrder;
  final List<({int untilMeters, int fee})> tiers;
  final int rampFromMeters;
  final int rampFeeAtStart;
  final int rampFeeAtEnd;
  final int maxDeliveryMeters;

  int? estimateDeliveryFee(double straightLineMeters) {
    final road = straightLineMeters * roadFactor;
    if (road >= maxDeliveryMeters) return null;
    for (final tier in tiers) {
      if (road < tier.untilMeters) return tier.fee;
    }
    final span = maxDeliveryMeters - rampFromMeters;
    final share = ((road - rampFromMeters) / span).clamp(0.0, 1.0);
    final raw = rampFeeAtStart + (rampFeeAtEnd - rampFeeAtStart) * share;
    return (raw / 50).round() * 50;
  }
}
