
class OrderDeliveryDto {
  const OrderDeliveryDto({
    required this.latitude,
    required this.longitude,
    required this.landmark,
    this.label,
    this.note,
    required this.distanceMeters,
    this.recipientName,
    this.recipientPhone,
    this.street,
    this.neighborhood,
    this.city,
    this.buildingDetails,
  });

  factory OrderDeliveryDto.fromJson(Map<String, dynamic> json) => OrderDeliveryDto(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    landmark: json['landmark'] as String,
    label: json['label'] as String?,
    note: json['note'] as String?,
    distanceMeters: (json['distanceMeters'] as num).toInt(),
    recipientName: json['recipientName'] as String?,
    recipientPhone: json['recipientPhone'] as String?,
    street: json['street'] as String?,
    neighborhood: json['neighborhood'] as String?,
    city: json['city'] as String?,
    buildingDetails: json['buildingDetails'] as String?,
  );

  final double latitude;
  final double longitude;
  final String landmark;
  final String? label;
  final String? note;
  final int distanceMeters;
  final String? recipientName;
  final String? recipientPhone;
  final String? street;
  final String? neighborhood;
  final String? city;
  final String? buildingDetails;

  String get fullAddress => [
    landmark,
    buildingDetails,
    street,
    neighborhood,
    city,
  ].whereType<String>().map((part) => part.trim()).where((part) => part.isNotEmpty).join(', ');
}
