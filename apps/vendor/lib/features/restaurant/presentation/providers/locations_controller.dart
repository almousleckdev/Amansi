import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/refreshable_controller.dart';
import '../../data/location_status.dart';
import '../../data/new_location.dart';
import '../../data/opening_day.dart';
import '../../data/restaurant_address.dart';
import '../../data/restaurant_location.dart';

class LocationsController extends RefreshableController<List<RestaurantLocation>> {
  @override
  Future<List<RestaurantLocation>> load() => ref.read(locationRepositoryProvider).list();

  Future<void> add(NewLocation location) =>
      changeAndReload(() => ref.read(locationRepositoryProvider).create(location));

  Future<void> changeAddress(RestaurantLocation location, RestaurantAddress address) => _change(
    location,
    () => ref.read(locationRepositoryProvider).changeAddress(location.id, address),
    (known) => known.copyWith(address: address),
  );

  Future<void> changeBookingSeats(RestaurantLocation location, int seats) => _change(
    location,
    () => ref.read(locationRepositoryProvider).changeBookingSeats(location.id, seats),
    (known) => known.copyWith(bookingSeats: seats),
  );

  Future<void> setStatus(RestaurantLocation location, LocationStatus status) => _change(
    location,
    () => ref.read(locationRepositoryProvider).setStatus(location.id, status),
    (known) => known.copyWith(status: status),
  );

  Future<void> changeOpeningDays(RestaurantLocation location, List<OpeningDay> days) => _change(
    location,
    () => ref.read(locationRepositoryProvider).changeOpeningDays(location.id, days),
    (known) => known.copyWith(openingDays: days),
  );

  Future<void> _change(
    RestaurantLocation location,
    Future<void> Function() send,
    RestaurantLocation Function(RestaurantLocation known) apply,
  ) => change(send, (locations) => [for (final known in locations) known.id == location.id ? apply(known) : known]);
}
