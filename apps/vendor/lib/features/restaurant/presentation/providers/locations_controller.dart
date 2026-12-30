import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/refreshable_controller.dart';
import '../../data/restaurant_location.dart';

class LocationsController extends RefreshableController<List<RestaurantLocation>> {
  @override
  Future<List<RestaurantLocation>> load() => ref.read(locationRepositoryProvider).list();

  Future<void> setOnline(RestaurantLocation location, {required bool online}) {
    final repository = ref.read(locationRepositoryProvider);
    return change(
      () => online ? repository.open(location.id) : repository.close(location.id),
      (locations) => [
        for (final known in locations)
          known.id == location.id ? RestaurantLocation(id: known.id, name: known.name, online: online) : known,
      ],
    );
  }
}
