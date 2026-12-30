import 'package:amansi_network/amansi_network.dart';

import 'location_repository.dart';
import 'location_status.dart';
import 'new_location.dart';
import 'opening_day.dart';
import 'restaurant_address.dart';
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
  Future<void> create(NewLocation location) => _client.post(_root, data: location.toJson());

  @override
  Future<void> changeAddress(String locationId, RestaurantAddress address) =>
      _client.put('$_root/$locationId', data: address.toJson());

  @override
  Future<void> changeBookingSeats(String locationId, int seats) =>
      _client.put('$_root/$locationId/booking-capacity', data: {'capacityPerSlot': seats});

  @override
  Future<void> setStatus(String locationId, LocationStatus status) {
    final action = switch (status) {
      LocationStatus.open => 'open',
      LocationStatus.paused => 'temporarily-unavailable',
      LocationStatus.closed => 'close',
    };
    return _client.post('$_root/$locationId/$action');
  }

  @override
  Future<void> changeOpeningDays(String locationId, List<OpeningDay> days) =>
      _client.put('$_root/$locationId/opening-hours', data: {'openingHours': OpeningDay.weekToJson(days)});
}
