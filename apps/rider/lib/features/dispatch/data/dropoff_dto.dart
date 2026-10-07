class DropoffDto {
  const DropoffDto({
    required this.landmark,
    required this.address,
    required this.note,
    required this.recipientName,
    required this.recipientPhone,
    required this.latitude,
    required this.longitude,
  });

  factory DropoffDto.fromJson(Map<String, dynamic> json) => DropoffDto(
    landmark: json['landmark'] as String,
    address: json['address'] as String,
    note: json['note'] as String?,
    recipientName: json['recipientName'] as String?,
    recipientPhone: json['recipientPhone'] as String?,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
  );

  final String landmark;
  final String address;
  final String? note;
  final String? recipientName;
  final String? recipientPhone;
  final double latitude;
  final double longitude;
}
