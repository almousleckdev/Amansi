import 'package:rider_app/features/profile/data/driver_me_dto.dart';
import 'package:rider_app/features/profile/data/profile_repository.dart';

import 'dispatch_json.dart';

class FakeProfileRepository implements ProfileRepository {
  DriverMeDto profile = DriverMeDto.fromJson(driverMeJson());

  @override
  Future<DriverMeDto> me() async => profile;
}
