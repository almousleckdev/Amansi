import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/restaurant/data/api_location_repository.dart';
import 'package:vendor_app/features/restaurant/data/location_status.dart';
import 'package:vendor_app/features/restaurant/data/new_location.dart';
import 'package:vendor_app/features/restaurant/data/opening_day.dart';

import '../../support/test_location.dart';

void main() {
  late RecordingHttpAdapter server;
  late ApiLocationRepository locations;

  setUp(() {
    server = RecordingHttpAdapter();
    locations = ApiLocationRepository(server.client);
  });

  test('reads the state and fills the days that are not open', () async {
    server.nextResponse = [
      for (final status in ['OPEN', 'TEMPORARILY_UNAVAILABLE', 'CLOSED'])
        {
          'id': '1',
          'name': 'Badala',
          'address': 'Rue 12, Badala',
          'city': 'Bamako',
          'province': 'Bamako',
          'latitude': 12.61,
          'longitude': -7.97,
          'bookingCapacityPerSlot': 20,
          'status': status,
          'openingHours': [
            {'dayOfWeek': 'TUESDAY', 'opensAt': '09:30:00', 'closesAt': '01:00:00'},
          ],
        },
    ];
    final found = await locations.list();

    expect(found.map((location) => location.status), LocationStatus.values);
    expect(found.map((location) => location.online), [true, false, false]);
    expect((found.first.name, found.first.address.latitude, found.first.bookingSeats), ('Badala', 12.61, 20));
    final week = found.first.openingDays;
    expect(week, hasLength(7));
    expect(week.where((day) => day.isOpen).single.weekday, DateTime.tuesday);
    expect((week[1].opensAt, week[1].closesAt, week[1].closesNextDay), (570, 60, true));
  });

  test('each state has its own call', () async {
    for (final status in LocationStatus.values) {
      await locations.setStatus('1', status);
    }

    expect(server.requests.map((request) => request.path), [
      '/api/v1/vendor/locations/1/open',
      '/api/v1/vendor/locations/1/temporarily-unavailable',
      '/api/v1/vendor/locations/1/close',
    ]);
  });

  test('an address and its places are sent to their own calls', () async {
    final address = testAddress('Badala');
    await locations.changeAddress('1', address);
    expect((server.method, server.path), ('PUT', '/api/v1/vendor/locations/1'));
    expect(server.body, address.toJson());

    await locations.changeBookingSeats('1', 40);
    expect((server.method, server.path), ('PUT', '/api/v1/vendor/locations/1/booking-capacity'));
    expect(server.body, {'capacityPerSlot': 40});

    await locations.create(NewLocation(address: address, openingDays: [OpeningDay.wholeWeek.first]));
    expect((server.method, server.path), ('POST', '/api/v1/vendor/locations'));
    expect(server.body, {
      ...address.toJson(),
      'openingHours': [
        {'dayOfWeek': 'MONDAY', 'opensAt': '08:00', 'closesAt': '22:00'},
      ],
    });
  });

  test('only the open days are sent', () async {
    await locations.changeOpeningDays('1', [
      OpeningDay.wholeWeek.first,
      OpeningDay.wholeWeek.last.copyWith(isOpen: false),
    ]);

    expect((server.method, server.path), ('PUT', '/api/v1/vendor/locations/1/opening-hours'));
    expect(server.body, {
      'openingHours': [
        {'dayOfWeek': 'MONDAY', 'opensAt': '08:00', 'closesAt': '22:00'},
      ],
    });
  });
}
