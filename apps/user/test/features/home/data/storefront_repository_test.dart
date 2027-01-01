import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/home/data/storefront_repository.dart';

Map<String, dynamic> _location() => {
  'id': 'loc-1',
  'name': 'Chez Fatou - ACI 2000',
  'address': 'ACI 2000',
  'city': 'Bamako',
  'province': 'District',
  'latitude': 12.6392,
  'longitude': -8.0029,
  'phoneNumber': '+22370000000',
  'openingHours': [],
  'business': {'id': 'biz-1', 'displayName': 'Chez Fatou', 'logoUrl': null, 'type': 'RESTAURANT'},
  'availability': 'OPEN',
  'nextOpensAt': null,
  'distanceMeters': 1200.0,
  'deliverable': true,
  'canOrder': true,
  'cannotOrderReason': null,
};

void main() {
  late RecordingHttpAdapter adapter;
  late StorefrontRepository repository;

  setUp(() {
    adapter = RecordingHttpAdapter();
    repository = StorefrontRepository(adapter.client);
  });

  test('lists nearby locations mapping every item', () async {
    adapter.nextResponse = {
      'items': [_location()],
      'page': 0,
      'size': 20,
      'total': 1,
    };

    final result = await repository.listNearby(latitude: 12.6392, longitude: -8.0029);

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/customer/storefront/locations');
    expect(adapter.queryParameters, {'lat': 12.6392, 'lng': -8.0029});
    expect(result, hasLength(1));
    expect(result.first.businessDisplayName, 'Chez Fatou');
  });

  test('omits lat/lng query params when neither is provided', () async {
    adapter.nextResponse = {'items': [], 'page': 0, 'size': 20, 'total': 0};

    await repository.listNearby();

    expect(adapter.queryParameters, isEmpty);
  });

  test('fetches a location menu with the pin when there is one', () async {
    adapter.nextResponse = {'location': _location(), 'menuGroups': [], 'uncategorized': []};

    final menu = await repository.fetchMenu('loc-1', latitude: 12.6392, longitude: -8.0029);

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/customer/storefront/locations/loc-1/menu');
    expect(adapter.queryParameters, {'lat': 12.6392, 'lng': -8.0029});
    expect(menu.location.id, 'loc-1');
  });

  test('fetches a location menu without a pin', () async {
    adapter.nextResponse = {'location': _location(), 'menuGroups': [], 'uncategorized': []};

    await repository.fetchMenu('loc-1');

    expect(adapter.queryParameters, isEmpty);
  });

  test('the table of a scanned code comes with its restaurant', () async {
    adapter.nextResponse = {'number': 5, 'seats': 4, 'location': _location()};

    final table = await repository.fetchTable('a1b2c3');

    expect(adapter.path, '/api/v1/customer/storefront/tables/a1b2c3');
    expect((table.number, table.location.businessDisplayName), (5, 'Chez Fatou'));
  });
}
