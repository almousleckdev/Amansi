class InvitationLimitsDto {
  const InvitationLimitsDto({required this.maxReferrals, required this.validityDays, required this.cooldownDays});

  factory InvitationLimitsDto.fromJson(Map<String, dynamic> json) => InvitationLimitsDto(
    maxReferrals: (json['maxReferrals'] as num).toInt(),
    validityDays: (json['validityDays'] as num).toInt(),
    cooldownDays: (json['cooldownDays'] as num).toInt(),
  );

  final int maxReferrals;
  final int validityDays;
  final int cooldownDays;
}
