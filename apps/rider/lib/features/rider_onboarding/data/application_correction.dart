class ApplicationCorrection {
  const ApplicationCorrection({
    required this.firstName,
    required this.lastName,
    required this.province,
    required this.city,
    required this.emergencyName,
    required this.emergencyRelationship,
    required this.emergencyPhone,
    required this.nationalIdNumber,
    required this.vehicleType,
    this.plateNumber,
    this.vehicleColor,
  });

  final String firstName;
  final String lastName;
  final String province;
  final String city;
  final String emergencyName;
  final String emergencyRelationship;
  final String emergencyPhone;
  final String nationalIdNumber;
  final String vehicleType;
  final String? plateNumber;
  final String? vehicleColor;
}
