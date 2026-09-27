class AddressDto {
  const AddressDto({
    required this.id,
    required this.label,
    required this.latitude,
    required this.longitude,
    required this.landmark,
    this.deliveryNote,
    required this.recipientName,
    required this.recipientPhone,
    this.street,
    this.neighborhood,
    this.city,
    this.buildingDetails,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String label;
  final double latitude;
  final double longitude;
  final String landmark;
  final String? deliveryNote;
  final String recipientName;
  final String recipientPhone;
  final String? street;
  final String? neighborhood;
  final String? city;
  final String? buildingDetails;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory AddressDto.fromJson(Map<String, dynamic> json) => AddressDto(
        id: json['id'] as String,
        label: json['label'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        landmark: json['landmark'] as String,
        deliveryNote: json['deliveryNote'] as String?,
        recipientName: json['recipientName'] as String,
        recipientPhone: json['recipientPhone'] as String,
        street: json['street'] as String?,
        neighborhood: json['neighborhood'] as String?,
        city: json['city'] as String?,
        buildingDetails: json['buildingDetails'] as String?,
        isDefault: json['isDefault'] as bool,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
