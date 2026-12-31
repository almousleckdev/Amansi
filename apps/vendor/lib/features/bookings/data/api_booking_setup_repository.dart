import 'package:amansi_network/amansi_network.dart';

import 'booking_settings.dart';
import 'booking_setup.dart';
import 'booking_setup_repository.dart';
import 'dining_table.dart';
import 'dining_table_details.dart';
import 'first_tables.dart';

class ApiBookingSetupRepository implements BookingSetupRepository {
  const ApiBookingSetupRepository(this._client);

  static String _location(String id) => '${ApiActor.vendor.apiRoot}/locations/$id';

  final ApiClient _client;

  @override
  Future<BookingSetup> setupOf(String locationId) async {
    final [settings, tables] = await Future.wait([
      _client.get('${_location(locationId)}/booking-settings'),
      _client.get('${_location(locationId)}/tables'),
    ]);
    return BookingSetup(
      settings: BookingSettings.fromJson(settings.data as Map<String, dynamic>),
      tables: [for (final table in tables.data as List<dynamic>) DiningTable.fromJson(table as Map<String, dynamic>)],
    );
  }

  @override
  Future<void> saveSettings(String locationId, BookingSettings settings) =>
      _client.put('${_location(locationId)}/booking-settings', data: settings.toJson());

  @override
  Future<void> start(String locationId, FirstTables tables) =>
      _client.post('${_location(locationId)}/tables/start', data: tables.toJson());

  @override
  Future<void> addTable(String locationId, DiningTableDetails details) =>
      _client.post('${_location(locationId)}/tables', data: details.toJson());

  @override
  Future<void> changeTable(String locationId, String tableId, DiningTableDetails details) =>
      _client.put('${_location(locationId)}/tables/$tableId', data: details.toJson());

  @override
  Future<void> useTable(String locationId, String tableId, {required bool inUse}) =>
      _client.post('${_location(locationId)}/tables/$tableId/${inUse ? 'switch-on' : 'switch-off'}');
}
