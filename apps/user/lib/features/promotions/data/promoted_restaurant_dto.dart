class PromotedRestaurantDto {
  const PromotedRestaurantDto({required this.locationId, required this.name, this.logoUrl, this.coverImageUrl});

  factory PromotedRestaurantDto.fromJson(Map<String, dynamic> json) => PromotedRestaurantDto(
    locationId: json['locationId'] as String,
    name: json['name'] as String,
    logoUrl: json['logoUrl'] as String?,
    coverImageUrl: json['coverImageUrl'] as String?,
  );

  final String locationId;
  final String name;
  final String? logoUrl;
  final String? coverImageUrl;
}
