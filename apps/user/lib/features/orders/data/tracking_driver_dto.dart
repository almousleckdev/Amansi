class TrackingDriverDto {
  const TrackingDriverDto({
    required this.name,
    required this.phoneNumber,
    this.vehicleType,
    this.plateNumber,
    this.photoUrl,
  });

  factory TrackingDriverDto.fromJson(Map<String, dynamic> json) => TrackingDriverDto(
    name: json['name'] as String,
    phoneNumber: json['phoneNumber'] as String,
    vehicleType: json['vehicleType'] as String?,
    plateNumber: json['plateNumber'] as String?,
    photoUrl: json['photoUrl'] as String?,
  );

  final String name;
  final String phoneNumber;
  final String? vehicleType;
  final String? plateNumber;
  final String? photoUrl;
}
