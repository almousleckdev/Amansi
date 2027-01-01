class VisitedRestaurant {
  const VisitedRestaurant({
    required this.locationId,
    required this.businessName,
    required this.locationName,
    this.address,
    this.city,
    this.phoneNumber,
    this.logoUrl,
  });

  factory VisitedRestaurant.fromJson(Map<String, dynamic> json) => VisitedRestaurant(
    locationId: json['locationId'] as String,
    businessName: json['businessName'] as String,
    locationName: json['locationName'] as String,
    address: json['address'] as String?,
    city: json['city'] as String?,
    phoneNumber: json['phoneNumber'] as String?,
    logoUrl: json['logoUrl'] as String?,
  );

  final String locationId;
  final String businessName;
  final String locationName;
  final String? address;
  final String? city;
  final String? phoneNumber;
  final String? logoUrl;
}
