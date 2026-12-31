import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/bookings/data/booking_settings.dart';
import 'package:vendor_app/features/bookings/data/booking_setup.dart';
import 'package:vendor_app/features/bookings/data/booking_setup_repository.dart';
import 'package:vendor_app/features/bookings/data/booking_table.dart';
import 'package:vendor_app/features/bookings/data/dining_table.dart';
import 'package:vendor_app/features/bookings/data/dining_table_details.dart';
import 'package:vendor_app/features/bookings/data/first_tables.dart';

import 'test_bookings.dart';

class FakeBookingSetupRepository implements BookingSetupRepository {
  BookingSettings settings = const BookingSettings(
    acceptsBookings: true,
    visitMinutes: 120,
    minNoticeHours: 2,
    largestParty: 20,
  );
  List<DiningTable> tables = [
    DiningTable(table: testTable(1, area: 'Terrasse'), active: true),
    DiningTable(table: testTable(2, seats: 2), active: false),
  ];
  ApiException? failure;
  ApiException? settingsFailure;
  final List<String> changes = [];

  void _change(String entry) {
    if (failure case final failure?) throw failure;
    changes.add(entry);
  }

  @override
  Future<BookingSetup> setupOf(String locationId) async => BookingSetup(settings: settings, tables: tables);

  @override
  Future<void> saveSettings(String locationId, BookingSettings changed) async {
    if (settingsFailure case final failure?) throw failure;
    _change('settings $locationId ${changed.toJson()}');
    settings = changed;
  }

  @override
  Future<void> start(String locationId, FirstTables first) async {
    _change('start $locationId ${first.ofTwo} ${first.ofFour} ${first.ofEight}');
    tables = [
      for (var number = 1; number <= first.count; number++) DiningTable(table: testTable(number), active: true),
    ];
  }

  @override
  Future<void> addTable(String locationId, DiningTableDetails details) async {
    _change('add ${details.number} ${details.seats} ${details.area}');
    tables = [
      ...tables,
      DiningTable(
        table: testTable(details.number, seats: details.seats, area: details.area),
        active: true,
      ),
    ];
  }

  @override
  Future<void> changeTable(String locationId, String tableId, DiningTableDetails details) async {
    _change('change $tableId ${details.number} ${details.seats} ${details.area}');
    _replace(
      tableId,
      (known) => DiningTable(
        table: BookingTable(id: tableId, number: details.number, seats: details.seats, area: details.area),
        active: known.active,
      ),
    );
  }

  @override
  Future<void> useTable(String locationId, String tableId, {required bool inUse}) async {
    _change('${inUse ? 'use' : 'stop'} $tableId');
    _replace(tableId, (known) => DiningTable(table: known.table, active: inUse));
  }

  void _replace(String tableId, DiningTable Function(DiningTable known) apply) =>
      tables = [for (final known in tables) known.table.id == tableId ? apply(known) : known];
}
