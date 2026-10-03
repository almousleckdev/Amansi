class StorefrontLocationDto {
  const StorefrontLocationDto({
    required this.id,
    required this.name,
    required this.address,
    required this.businessDisplayName,
    this.businessLogoUrl,
    required this.availability,
    this.nextOpensAt,
    this.distanceMeters,
    required this.canOrder,
    this.cannotOrderReason,
  });

  final String id;
  final String name;
  final String address;
  final String businessDisplayName;
  final String? businessLogoUrl;
  final String availability;
  final DateTime? nextOpensAt;
  final double? distanceMeters;
  final bool canOrder;
  final String? cannotOrderReason;

  factory StorefrontLocationDto.fromJson(Map<String, dynamic> json) {
    final business = json['business'] as Map<String, dynamic>;
    return StorefrontLocationDto(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      businessDisplayName: business['displayName'] as String,
      businessLogoUrl: business['logoUrl'] as String?,
      availability: json['availability'] as String,
      nextOpensAt: json['nextOpensAt'] != null
          ? DateTime.parse(json['nextOpensAt'] as String)
          : null,
      distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
      canOrder: json['canOrder'] as bool,
      cannotOrderReason: json['cannotOrderReason'] as String?,
    );
  }
}
