class PickupDto {
  const PickupDto({
    required this.name,
    required this.address,
    required this.phoneNumber,
    required this.latitude,
    required this.longitude,
  });

  factory PickupDto.fromJson(Map<String, dynamic> json) => PickupDto(
    name: json['name'] as String,
    address: json['address'] as String,
    phoneNumber: json['phoneNumber'] as String?,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
  );

  final String name;
  final String address;
  final String? phoneNumber;
  final double latitude;
  final double longitude;
}
