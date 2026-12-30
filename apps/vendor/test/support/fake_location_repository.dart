import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/restaurant/data/location_repository.dart';
import 'package:vendor_app/features/restaurant/data/location_status.dart';
import 'package:vendor_app/features/restaurant/data/opening_day.dart';
import 'package:vendor_app/features/restaurant/data/restaurant_location.dart';

class FakeLocationRepository implements LocationRepository {
  List<RestaurantLocation> locations = const [
    RestaurantLocation(id: 'badalabougou', name: 'Badalabougou', status: LocationStatus.open),
  ];
  ApiException? failure;
  final List<String> changes = [];

  void _change(String entry, String locationId, RestaurantLocation Function(RestaurantLocation known) apply) {
    if (failure case final failure?) throw failure;
    changes.add(entry);
    locations = [for (final location in locations) location.id == locationId ? apply(location) : location];
  }

  @override
  Future<List<RestaurantLocation>> list() async => locations;

  @override
  Future<void> setStatus(String locationId, LocationStatus status) async =>
      _change('${status.name} $locationId', locationId, (known) => known.copyWith(status: status));

  @override
  Future<void> changeOpeningDays(String locationId, List<OpeningDay> days) async =>
      _change('hours $locationId', locationId, (known) => known.copyWith(openingDays: days));
}
