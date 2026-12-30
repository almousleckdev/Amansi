import 'opening_day.dart';
import 'restaurant_address.dart';

class NewLocation {
  const NewLocation({required this.address, required this.openingDays});

  final RestaurantAddress address;
  final List<OpeningDay> openingDays;

  Map<String, dynamic> toJson() => {...address.toJson(), 'openingHours': OpeningDay.weekToJson(openingDays)};
}
