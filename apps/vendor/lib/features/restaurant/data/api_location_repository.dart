import 'package:amansi_network/amansi_network.dart';

import 'location_repository.dart';
import 'restaurant_location.dart';

class ApiLocationRepository implements LocationRepository {
  const ApiLocationRepository(this._client);

  static final _root = '${ApiActor.vendor.apiRoot}/locations';

  final ApiClient _client;

  @override
  Future<List<RestaurantLocation>> list() async {
    final response = await _client.get(_root);
    return [
      for (final location in response.data as List<dynamic>)
        RestaurantLocation.fromJson(location as Map<String, dynamic>),
    ];
  }

  @override
  Future<void> open(String locationId) => _client.post('$_root/$locationId/open');

  @override
  Future<void> close(String locationId) => _client.post('$_root/$locationId/close');
}
