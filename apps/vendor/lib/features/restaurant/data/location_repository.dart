import 'restaurant_location.dart';

abstract interface class LocationRepository {
  Future<List<RestaurantLocation>> list();

  Future<void> open(String locationId);

  Future<void> close(String locationId);
}
