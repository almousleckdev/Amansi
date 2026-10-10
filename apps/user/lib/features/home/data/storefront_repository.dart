import '../../../core/network/api_client.dart';
import 'storefront_location_dto.dart';

class StorefrontRepository {
  StorefrontRepository(this._client);

  final ApiClient _client;
  static const _basePath = '/api/v1/customer/storefront/locations';

  Future<List<StorefrontLocationDto>> listNearby({double? latitude, double? longitude}) async {
    final response = await _client.get(
      _basePath,
      queryParameters: {
        'lat': ?latitude,
        'lng': ?longitude,
      },
    );
    final items = (response.data as Map<String, dynamic>)['items'] as List;
    return items
        .map((json) => StorefrontLocationDto.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
