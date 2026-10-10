class SelfProfileChanges {
  const SelfProfileChanges({
    required this.province,
    required this.city,
    required this.vehicleColor,
    required this.emergencyName,
    required this.emergencyRelationship,
    required this.emergencyPhone,
    required this.emergencyAddress,
  });

  final String province;
  final String city;
  final String vehicleColor;
  final String emergencyName;
  final String emergencyRelationship;
  final String emergencyPhone;
  final String emergencyAddress;

  Map<String, dynamic> toJson() => {
    'province': province,
    'city': city,
    'vehicleColor': vehicleColor,
    'emergencyName': emergencyName,
    'emergencyRelationship': emergencyRelationship,
    'emergencyPhone': emergencyPhone,
    'emergencyAddress': emergencyAddress,
  };
}
