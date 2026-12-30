import 'opening_day.dart';

class RestaurantAddress {
  const RestaurantAddress({
    required this.name,
    required this.address,
    required this.city,
    required this.province,
    required this.latitude,
    required this.longitude,
    required this.openingDays,
  });

  final String name;
  final String address;
  final String city;
  final String province;
  final double latitude;
  final double longitude;
  final List<OpeningDay> openingDays;

  Map<String, dynamic> toJson() => {
    'name': name,
    'address': address,
    'city': city,
    'province': province,
    'latitude': latitude,
    'longitude': longitude,
    'openingHours': [
      for (final day in openingDays)
        if (day.isOpen) day.toJson(),
    ],
  };
}
