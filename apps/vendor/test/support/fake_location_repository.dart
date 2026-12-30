import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/restaurant/data/location_repository.dart';
import 'package:vendor_app/features/restaurant/data/restaurant_location.dart';

class FakeLocationRepository implements LocationRepository {
  List<RestaurantLocation> locations = const [
    RestaurantLocation(id: 'badalabougou', name: 'Badalabougou', online: true),
  ];
  ApiException? failure;
  final List<String> changes = [];

  void _set(String action, String locationId, {required bool online}) {
    if (failure case final failure?) throw failure;
    changes.add('$action $locationId');
    locations = [
      for (final location in locations)
        location.id == locationId ? RestaurantLocation(id: location.id, name: location.name, online: online) : location,
    ];
  }

  @override
  Future<List<RestaurantLocation>> list() async => locations;

  @override
  Future<void> open(String locationId) async => _set('open', locationId, online: true);

  @override
  Future<void> close(String locationId) async => _set('close', locationId, online: false);
}
