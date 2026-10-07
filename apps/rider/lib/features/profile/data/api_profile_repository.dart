import '../../../core/network/api_client.dart';
import 'driver_me_dto.dart';
import 'profile_repository.dart';

class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this._client);

  final ApiClient _client;

  @override
  Future<DriverMeDto> me() async =>
      DriverMeDto.fromJson((await _client.get('/api/v1/driver/me')).data as Map<String, dynamic>);
}
