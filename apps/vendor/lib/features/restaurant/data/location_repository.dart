import 'location_status.dart';
import 'opening_day.dart';
import 'restaurant_location.dart';

abstract interface class LocationRepository {
  Future<List<RestaurantLocation>> list();

  Future<void> setStatus(String locationId, LocationStatus status);

  Future<void> changeOpeningDays(String locationId, List<OpeningDay> days);
}
