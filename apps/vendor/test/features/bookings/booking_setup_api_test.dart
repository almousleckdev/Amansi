import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/bookings/data/api_booking_setup_repository.dart';
import 'package:vendor_app/features/bookings/data/booking_settings.dart';
import 'package:vendor_app/features/bookings/data/dining_table_details.dart';
import 'package:vendor_app/features/bookings/data/first_tables.dart';

void main() {
  late RecordingHttpAdapter server;
  late ApiBookingSetupRepository setup;
  const root = '/api/v1/vendor/locations/l1';

  setUp(() {
    server = RecordingHttpAdapter();
    setup = ApiBookingSetupRepository(server.client);
  });

  test('the rules are read and sent back as the server wrote them', () async {
    final json = {
      'acceptsBookings': true,
      'visitMinutes': 90,
      'minNoticeHours': 4,
      'largestParty': 12,
      'closedDays': ['2027-01-02'],
    };
    server.nextResponse = null;
    await setup.saveSettings('l1', BookingSettings.fromJson(json));

    expect((server.method, server.path), ('PUT', '$root/booking-settings'));
    expect(server.body, json);
  });

  test('tables are started, added, changed and switched with their own calls', () async {
    const details = DiningTableDetails(number: 7, seats: 6, area: 'Terrasse');
    await setup.start('l1', const FirstTables(ofTwo: 4, ofFour: 3, ofEight: 1));
    await setup.addTable('l1', details);
    await setup.changeTable('l1', 't7', details);
    await setup.useTable('l1', 't7', inUse: false);
    await setup.useTable('l1', 't7', inUse: true);

    expect(server.requests.map((request) => '${request.method} ${request.path}'), [
      'POST $root/tables/start',
      'POST $root/tables',
      'PUT $root/tables/t7',
      'POST $root/tables/t7/switch-off',
      'POST $root/tables/t7/switch-on',
    ]);
    expect(server.requests.take(2).map((request) => request.body), [
      {'tablesOfTwo': 4, 'tablesOfFour': 3, 'tablesOfEight': 1},
      {'number': 7, 'seats': 6, 'area': 'Terrasse'},
    ]);
  });
}
