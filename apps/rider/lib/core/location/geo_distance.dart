import 'dart:math' as math;

import 'geo_position.dart';

class GeoDistance {
  const GeoDistance._();

  static const _earthRadiusMeters = 6371000.0;

  static double metersBetween(GeoPosition from, GeoPosition to) {
    final fromLatitude = _radians(from.latitude);
    final toLatitude = _radians(to.latitude);
    final latitudeDelta = _radians(to.latitude - from.latitude);
    final longitudeDelta = _radians(to.longitude - from.longitude);
    final haversine =
        math.pow(math.sin(latitudeDelta / 2), 2) +
        math.cos(fromLatitude) * math.cos(toLatitude) * math.pow(math.sin(longitudeDelta / 2), 2);
    return 2 * _earthRadiusMeters * math.asin(math.min(1, math.sqrt(haversine)));
  }

  static double _radians(double degrees) => degrees * math.pi / 180;
}
