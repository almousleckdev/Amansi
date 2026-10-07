class DriverMeDto {
  const DriverMeDto({
    required this.id,
    required this.phoneNumber,
    required this.firstName,
    required this.lastName,
    required this.status,
    required this.availability,
    required this.vehicleType,
    required this.plateNumber,
    required this.vehicleColor,
    required this.profilePhotoUrl,
  });

  factory DriverMeDto.fromJson(Map<String, dynamic> json) => DriverMeDto(
    id: json['id'] as String,
    phoneNumber: json['phoneNumber'] as String,
    firstName: json['firstName'] as String?,
    lastName: json['lastName'] as String?,
    status: json['status'] as String,
    availability: json['availability'] as String,
    vehicleType: json['vehicleType'] as String?,
    plateNumber: json['plateNumber'] as String?,
    vehicleColor: json['vehicleColor'] as String?,
    profilePhotoUrl: json['profilePhotoUrl'] as String?,
  );

  final String id;
  final String phoneNumber;
  final String? firstName;
  final String? lastName;
  final String status;
  final String availability;
  final String? vehicleType;
  final String? plateNumber;
  final String? vehicleColor;
  final String? profilePhotoUrl;

  String get fullName => [firstName, lastName].whereType<String>().join(' ').trim();

  bool get isApproved => status == 'APPROVED';

  bool get isOnline => availability != 'OFFLINE';
}
