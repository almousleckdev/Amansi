import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/bookings/data/booking_settings.dart';
import 'package:vendor_app/features/bookings/data/booking_setup.dart';
import 'package:vendor_app/features/bookings/data/booking_setup_repository.dart';
import 'package:vendor_app/features/bookings/data/dining_table.dart';
import 'package:vendor_app/features/bookings/data/dining_table_details.dart';
import 'package:vendor_app/features/bookings/data/first_tables.dart';
import 'package:vendor_app/features/bookings/data/table_range.dart';

import 'test_bookings.dart';

class FakeBookingSetupRepository implements BookingSetupRepository {
  BookingSettings settings = const BookingSettings(
    acceptsBookings: true,
    visitMinutes: 120,
    minNoticeHours: 2,
    largestParty: 20,
  );
  List<DiningTable> tables = [testDiningTable(1, area: 'Terrasse'), testDiningTable(2, seats: 2, active: false)];
  List<ExtraOffer> extras = [];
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
    tables = [for (var number = 1; number <= first.count; number++) testDiningTable(number)];
  }

  @override
  Future<List<DiningTable>> addTables(String locationId, TableRange range) async {
    _change('add ${range.first}-${range.last} ${range.seats} ${range.area}');
    final used = {
      for (final table in tables)
        if (table.active) table.table.number,
    };
    final added = [
      for (var number = range.first; number <= range.last; number++)
        if (!used.contains(number)) testDiningTable(number, seats: range.seats, area: range.area),
    ];
    tables = [...tables, ...added];
    return added;
  }

  @override
  Future<void> replaceCode(String locationId, String tableId) async {
    _change('replace $tableId');
    _replace(tableId, (known) => DiningTable(table: known.table, active: known.active, link: '${known.link}new'));
  }

  @override
  Future<void> changeTable(String locationId, String tableId, DiningTableDetails details) async {
    _change('change $tableId ${details.number} ${details.seats} ${details.area}');
    _replace(
      tableId,
      (known) => DiningTable(
        table: BookingTable(id: tableId, number: details.number, seats: details.seats, area: details.area),
        active: known.active,
        link: known.link,
      ),
    );
  }

  @override
  Future<void> useTable(String locationId, String tableId, {required bool inUse}) async {
    _change('${inUse ? 'use' : 'stop'} $tableId');
    _replace(tableId, (known) => DiningTable(table: known.table, active: inUse, link: known.link));
  }

  void _replace(String tableId, DiningTable Function(DiningTable known) apply) =>
      tables = [for (final known in tables) known.table.id == tableId ? apply(known) : known];

  @override
  Future<List<ExtraOffer>> extrasOf(String locationId) async => extras;

  @override
  Future<void> saveExtras(String locationId, List<ExtraOffer> changed) async => extras = changed;
}
