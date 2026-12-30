import 'location_status.dart';
import 'new_location.dart';
import 'opening_day.dart';
import 'restaurant_address.dart';
import 'restaurant_location.dart';

abstract interface class LocationRepository {
  Future<List<RestaurantLocation>> list();

  Future<void> create(NewLocation location);

  Future<void> changeAddress(String locationId, RestaurantAddress address);

  Future<void> changeBookingSeats(String locationId, int seats);

  Future<void> setStatus(String locationId, LocationStatus status);

  Future<void> changeOpeningDays(String locationId, List<OpeningDay> days);
}
