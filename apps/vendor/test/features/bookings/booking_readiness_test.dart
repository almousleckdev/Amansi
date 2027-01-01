import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/bookings/data/booking_readiness.dart';
import 'package:vendor_app/features/bookings/data/booking_settings.dart';
import 'package:vendor_app/features/bookings/data/booking_setup.dart';
import 'package:vendor_app/features/bookings/data/dining_table.dart';
import 'package:vendor_app/features/restaurant/data/opening_day.dart';

import '../../support/test_bookings.dart';
import '../../support/test_location.dart';

void main() {
  BookingSetup setup({bool accepts = true, List<bool> tables = const [true]}) => BookingSetup(
    settings: BookingSettings(acceptsBookings: accepts, visitMinutes: 120, minNoticeHours: 2, largestParty: 20),
    tables: [for (final (index, active) in tables.indexed) DiningTable(table: testTable(index + 1), active: active)],
  );

  test('customers can book when hours, a table and the switch are there', () {
    expect(BookingReadiness.of(testLocation(), setup()), BookingReadiness.open);
  });

  test('the first thing missing is named', () {
    final closedAllWeek = testLocation(openingDays: OpeningDay.weekFromJson(const []));
    expect(BookingReadiness.of(closedAllWeek, setup()), BookingReadiness.noHours);
    expect(BookingReadiness.of(testLocation(), setup(tables: [])), BookingReadiness.noTables);
    expect(BookingReadiness.of(testLocation(), setup(tables: [false])), BookingReadiness.noTables);
    expect(BookingReadiness.of(testLocation(), setup(accepts: false)), BookingReadiness.switchedOff);
  });

  test('a restaurant that still uses a number of guests counts as having tables, until it enters them', () {
    expect(BookingReadiness.of(testLocation(bookingSeats: 20), setup(tables: [])), BookingReadiness.open);
    expect(BookingReadiness.of(testLocation(bookingSeats: 20), setup(tables: [false])), BookingReadiness.noTables);
  });
}
