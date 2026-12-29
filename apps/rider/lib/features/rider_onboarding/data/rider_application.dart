import 'rider_vehicle.dart';

class RiderApplication {
  const RiderApplication({
    required this.firstName,
    required this.lastName,
    required this.province,
    required this.city,
    required this.dateOfBirth,
    required this.emergencyName,
    required this.emergencyRelationship,
    required this.emergencyPhone,
    required this.nationalIdNumber,
    required this.vehicle,
    this.workType,
    this.gender,
    this.plateNumber,
    this.vehicleColor,
  });

  final String firstName;
  final String lastName;
  final String province;
  final String city;
  final DateTime dateOfBirth;
  final String emergencyName;
  final String emergencyRelationship;
  final String emergencyPhone;
  final String nationalIdNumber;
  final RiderVehicle vehicle;
  final String? workType;
  final String? gender;
  final String? plateNumber;
  final String? vehicleColor;
}
