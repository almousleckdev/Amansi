import 'package:amansi_bookings/amansi_bookings.dart';

import 'booking_settings.dart';
import 'booking_setup.dart';
import 'dining_table.dart';
import 'dining_table_details.dart';
import 'first_tables.dart';
import 'table_range.dart';

abstract interface class BookingSetupRepository {
  Future<BookingSetup> setupOf(String locationId);

  Future<void> saveSettings(String locationId, BookingSettings settings);

  Future<void> start(String locationId, FirstTables tables);

  Future<List<DiningTable>> addTables(String locationId, TableRange range);

  Future<void> changeTable(String locationId, String tableId, DiningTableDetails details);

  Future<void> useTable(String locationId, String tableId, {required bool inUse});

  Future<void> replaceCode(String locationId, String tableId);

  Future<List<ExtraOffer>> extrasOf(String locationId);

  Future<void> saveExtras(String locationId, List<ExtraOffer> extras);
}
