import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/features/footprint/data/footprint_entry_dto.dart';
import 'package:user_app/features/footprint/data/footprint_page_dto.dart';
import 'package:user_app/features/footprint/data/footprint_repository.dart';

class FakeFootprintRepository implements FootprintRepository {
  List<FootprintEntryDto> entries = [];
  ApiException? removeFailure;
  final List<String> calls = [];
  double? lastLatitude;

  @override
  Future<FootprintPageDto> page({required int page, double? latitude, double? longitude}) async {
    calls.add('page:$page');
    lastLatitude = latitude;
    return FootprintPageDto(items: entries, page: page, size: 20, total: entries.length);
  }

  @override
  Future<void> record(String businessId) async {
    calls.add('record:$businessId');
  }

  @override
  Future<void> remove(String businessId) async {
    calls.add('remove:$businessId');
    if (removeFailure != null) throw removeFailure!;
    entries = [
      for (final entry in entries)
        if (entry.businessId != businessId) entry,
    ];
  }

  @override
  Future<void> clear() async {
    calls.add('clear');
    entries = [];
  }
}

FootprintEntryDto footprintEntry({String businessId = 'business-1', String name = 'Chez Awa', bool available = true}) =>
    FootprintEntryDto(
      businessId: businessId,
      locationId: available ? 'loc-$businessId' : null,
      displayName: name,
      address: available ? 'ACI 2000, Bamako' : null,
      available: available,
      availability: available ? 'OPEN' : null,
      canOrder: available,
      ratingCount: 0,
      lastViewedAt: DateTime.utc(2026, 10, 8, 12),
    );
