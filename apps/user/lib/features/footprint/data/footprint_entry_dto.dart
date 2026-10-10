class FootprintEntryDto {
  const FootprintEntryDto({
    required this.businessId,
    required this.displayName,
    required this.available,
    required this.canOrder,
    required this.ratingCount,
    required this.lastViewedAt,
    this.locationId,
    this.logoUrl,
    this.coverImageUrl,
    this.address,
    this.availability,
    this.distanceMeters,
    this.ratingAverage,
  });

  factory FootprintEntryDto.fromJson(Map<String, dynamic> json) => FootprintEntryDto(
    businessId: json['businessId'] as String,
    locationId: json['locationId'] as String?,
    displayName: json['displayName'] as String,
    logoUrl: json['logoUrl'] as String?,
    coverImageUrl: json['coverImageUrl'] as String?,
    address: json['address'] as String?,
    available: json['available'] as bool,
    availability: json['availability'] as String?,
    canOrder: json['canOrder'] as bool,
    distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
    ratingAverage: (json['ratingAverage'] as num?)?.toDouble(),
    ratingCount: (json['ratingCount'] as num).toInt(),
    lastViewedAt: DateTime.parse(json['lastViewedAt'] as String),
  );

  final String businessId;
  final String? locationId;
  final String displayName;
  final String? logoUrl;
  final String? coverImageUrl;
  final String? address;
  final bool available;
  final String? availability;
  final bool canOrder;
  final double? distanceMeters;
  final double? ratingAverage;
  final int ratingCount;
  final DateTime lastViewedAt;

  bool get isOpen => availability == 'OPEN';
}
