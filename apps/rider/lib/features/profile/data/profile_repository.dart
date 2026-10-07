import 'driver_me_dto.dart';

abstract interface class ProfileRepository {
  Future<DriverMeDto> me();
}
