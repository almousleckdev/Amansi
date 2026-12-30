import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/restaurant/data/api_location_repository.dart';
import 'package:vendor_app/features/restaurant/data/restaurant_location.dart';

void main() {
  late RecordingHttpAdapter server;

  setUp(() => server = RecordingHttpAdapter());

  test('only an open location is online', () {
    for (final (status, online) in [('OPEN', true), ('CLOSED', false), ('TEMPORARILY_UNAVAILABLE', false)]) {
      expect(RestaurantLocation.fromJson({'id': '1', 'name': 'Badala', 'status': status}).online, online);
    }
  });

  test('opening and closing call the location', () async {
    final locations = ApiLocationRepository(server.client);
    await locations.open('1');
    await locations.close('1');

    expect(server.requests.map((request) => request.path), [
      '/api/v1/vendor/locations/1/open',
      '/api/v1/vendor/locations/1/close',
    ]);
  });
}
