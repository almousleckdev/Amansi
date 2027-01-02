class LoyaltyGiftDto {
  const LoyaltyGiftDto({
    required this.id,
    required this.locationId,
    required this.businessName,
    required this.dishName,
    required this.expiresAt,
  });

  factory LoyaltyGiftDto.fromJson(Map<String, dynamic> json) => LoyaltyGiftDto(
    id: json['id'] as String,
    locationId: json['locationId'] as String?,
    businessName: json['businessName'] as String,
    dishName: json['dishName'] as String,
    expiresAt: DateTime.parse(json['expiresAt'] as String),
  );

  final String id;
  final String? locationId;
  final String businessName;
  final String dishName;
  final DateTime expiresAt;
}
