import '../../data/rider_vehicle.dart';

class RequiredDocuments {
  const RequiredDocuments._();

  static const profilePhoto = ['PROFILE_PHOTO'];
  static const identity = ['NATIONAL_ID_FRONT', 'NATIONAL_ID_BACK'];
  static const licence = ['LICENSE_FRONT', 'LICENSE_BACK'];
  static const registration = ['VEHICLE_REGISTRATION'];

  static List<String> typesFor(RiderVehicle? vehicle) => [
    ...profilePhoto,
    ...identity,
    if (vehicle?.motorised ?? false) ...[...licence, ...registration],
  ];
}
