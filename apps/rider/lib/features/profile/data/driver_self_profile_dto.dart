class DriverSelfProfileDto {
  const DriverSelfProfileDto({
    required this.status,
    this.firstName,
    this.lastName,
    this.province,
    this.city,
    this.vehicleType,
    this.plateNumber,
    this.vehicleColor,
    this.profilePhotoUrl,
    this.emergencyName,
    this.emergencyRelationship,
    this.emergencyPhone,
    this.emergencyAddress,
  });

  factory DriverSelfProfileDto.fromJson(Map<String, dynamic> json) => DriverSelfProfileDto(
    status: json['status'] as String,
    firstName: json['firstName'] as String?,
    lastName: json['lastName'] as String?,
    province: json['province'] as String?,
    city: json['city'] as String?,
    vehicleType: json['vehicleType'] as String?,
    plateNumber: json['plateNumber'] as String?,
    vehicleColor: json['vehicleColor'] as String?,
    profilePhotoUrl: json['profilePhotoUrl'] as String?,
    emergencyName: json['emergencyName'] as String?,
    emergencyRelationship: json['emergencyRelationship'] as String?,
    emergencyPhone: json['emergencyPhone'] as String?,
    emergencyAddress: json['emergencyAddress'] as String?,
  );

  final String status;
  final String? firstName;
  final String? lastName;
  final String? province;
  final String? city;
  final String? vehicleType;
  final String? plateNumber;
  final String? vehicleColor;
  final String? profilePhotoUrl;
  final String? emergencyName;
  final String? emergencyRelationship;
  final String? emergencyPhone;
  final String? emergencyAddress;

  String get fullName => [firstName, lastName].whereType<String>().join(' ').trim();
}
