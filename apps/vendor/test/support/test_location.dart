import 'package:vendor_app/features/restaurant/data/location_status.dart';
import 'package:vendor_app/features/restaurant/data/opening_day.dart';
import 'package:vendor_app/features/restaurant/data/restaurant_address.dart';
import 'package:vendor_app/features/restaurant/data/restaurant_location.dart';

RestaurantAddress testAddress(
  String name, {
  String? address,
  String city = 'Bamako',
  String province = 'District de Bamako',
}) => RestaurantAddress(
  name: name,
  address: address ?? 'Rue 12, $name',
  city: city,
  province: province,
  latitude: 12.61,
  longitude: -7.97,
);

RestaurantLocation testLocation({
  String id = 'badalabougou',
  String name = 'Badalabougou',
  LocationStatus status = LocationStatus.open,
  List<OpeningDay> openingDays = OpeningDay.wholeWeek,
  int bookingSeats = 0,
}) => RestaurantLocation(
  id: id,
  address: testAddress(name),
  status: status,
  openingDays: openingDays,
  bookingSeats: bookingSeats,
);
