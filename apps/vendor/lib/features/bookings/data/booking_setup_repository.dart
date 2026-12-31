import 'booking_settings.dart';
import 'booking_setup.dart';
import 'dining_table_details.dart';
import 'first_tables.dart';

abstract interface class BookingSetupRepository {
  Future<BookingSetup> setupOf(String locationId);

  Future<void> saveSettings(String locationId, BookingSettings settings);

  Future<void> start(String locationId, FirstTables tables);

  Future<void> addTable(String locationId, DiningTableDetails details);

  Future<void> changeTable(String locationId, String tableId, DiningTableDetails details);

  Future<void> useTable(String locationId, String tableId, {required bool inUse});
}
