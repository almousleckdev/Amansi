import 'package:geolocator/geolocator.dart';

class LatLng {
  const LatLng({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  double metersTo(LatLng other) => Geolocator.distanceBetween(latitude, longitude, other.latitude, other.longitude);
}
