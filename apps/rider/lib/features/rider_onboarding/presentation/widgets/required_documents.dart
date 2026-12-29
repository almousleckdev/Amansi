import '../../data/rider_vehicle.dart';

class RequiredDocuments {
  const RequiredDocuments._();

  static const registration = 'VEHICLE_REGISTRATION';
  static const insurance = 'INSURANCE';

  static List<String> typesFor(RiderVehicle? vehicle) => [
    'PROFILE_PHOTO',
    'NATIONAL_ID_FRONT',
    'NATIONAL_ID_BACK',
    if (vehicle?.motorised ?? false) 'LICENSE_FRONT',
    if (vehicle == RiderVehicle.car) registration,
  ];

  static List<String> optionalFor(RiderVehicle? vehicle) => [if (vehicle == RiderVehicle.car) insurance];
}
