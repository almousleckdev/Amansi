class RestaurantAddress {
  const RestaurantAddress({
    required this.name,
    required this.address,
    required this.city,
    required this.province,
    required this.latitude,
    required this.longitude,
  });

  factory RestaurantAddress.fromJson(Map<String, dynamic> json) => RestaurantAddress(
    name: json['name'] as String,
    address: json['address'] as String,
    city: json['city'] as String,
    province: json['province'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
  );

  final String name;
  final String address;
  final String city;
  final String province;
  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => {
    'name': name,
    'address': address,
    'city': city,
    'province': province,
    'latitude': latitude,
    'longitude': longitude,
  };
}
