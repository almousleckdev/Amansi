
class OrderLocationDto {
  const OrderLocationDto({required this.id, required this.name, this.latitude, this.longitude, this.phoneNumber});

  factory OrderLocationDto.fromJson(Map<String, dynamic> json) => OrderLocationDto(
    id: json['id'] as String,
    name: json['name'] as String,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    phoneNumber: json['phoneNumber'] as String?,
  );

  final String id;
  final String name;
  final double? latitude;
  final double? longitude;
  final String? phoneNumber;
}
