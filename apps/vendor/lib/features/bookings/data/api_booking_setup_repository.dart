import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';

import 'booking_settings.dart';
import 'booking_setup.dart';
import 'booking_setup_repository.dart';
import 'dining_table.dart';
import 'dining_table_details.dart';
import 'first_tables.dart';
import 'table_range.dart';

class ApiBookingSetupRepository implements BookingSetupRepository {
  const ApiBookingSetupRepository(this._client);

  static String _location(String id) => '${ApiActor.vendor.apiRoot}/locations/$id';

  static List<DiningTable> _tablesFrom(dynamic json) => [
    for (final table in json as List<dynamic>) DiningTable.fromJson(table as Map<String, dynamic>),
  ];

  final ApiClient _client;

  @override
  Future<BookingSetup> setupOf(String locationId) async {
    final [settings, tables] = await Future.wait([
      _client.get('${_location(locationId)}/booking-settings'),
      _client.get('${_location(locationId)}/tables'),
    ]);
    return BookingSetup(
      settings: BookingSettings.fromJson(settings.data as Map<String, dynamic>),
      tables: _tablesFrom(tables.data),
    );
  }

  @override
  Future<void> saveSettings(String locationId, BookingSettings settings) =>
      _client.put('${_location(locationId)}/booking-settings', data: settings.toJson());

  @override
  Future<void> start(String locationId, FirstTables tables) =>
      _client.post('${_location(locationId)}/tables/start', data: tables.toJson());

  @override
  Future<List<DiningTable>> addTables(String locationId, TableRange range) async {
    final added = await _client.post('${_location(locationId)}/tables/range', data: range.toJson());
    return _tablesFrom(added.data);
  }

  @override
  Future<void> changeTable(String locationId, String tableId, DiningTableDetails details) =>
      _client.put('${_location(locationId)}/tables/$tableId', data: details.toJson());

  @override
  Future<void> useTable(String locationId, String tableId, {required bool inUse}) =>
      _client.post('${_location(locationId)}/tables/$tableId/${inUse ? 'switch-on' : 'switch-off'}');

  @override
  Future<void> replaceCode(String locationId, String tableId) =>
      _client.post('${_location(locationId)}/tables/$tableId/replace-code');

  @override
  Future<List<ExtraOffer>> extrasOf(String locationId) async {
    final response = await _client.get(_extras(locationId));
    return ExtraOffer.listFromJson((response.data as Map<String, dynamic>)['extras']);
  }

  @override
  Future<void> saveExtras(String locationId, List<ExtraOffer> extras) => _client.put(
    _extras(locationId),
    data: {
      'extras': [for (final extra in extras) extra.toJson()],
    },
  );

  static String _extras(String locationId) => '${_location(locationId)}/booking-extras';
}
