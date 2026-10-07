import 'dart:math' as math;

class MapFraming {
  const MapFraming._();

  static const followZoom = 15.5;
  static const followBeyondMeters = 1500.0;

  static const _earthRadiusMeters = 6371000.0;

  static double metersBetween(double fromLatitude, double fromLongitude, double toLatitude, double toLongitude) {
    final latitudeDelta = _radians(toLatitude - fromLatitude);
    final longitudeDelta = _radians(toLongitude - fromLongitude);
    final a =
        math.pow(math.sin(latitudeDelta / 2), 2) +
        math.cos(_radians(fromLatitude)) * math.cos(_radians(toLatitude)) * math.pow(math.sin(longitudeDelta / 2), 2);
    return 2 * _earthRadiusMeters * math.asin(math.sqrt(a));
  }

  static bool followsRider({
    required double riderLatitude,
    required double riderLongitude,
    required double targetLatitude,
    required double targetLongitude,
  }) => metersBetween(riderLatitude, riderLongitude, targetLatitude, targetLongitude) > followBeyondMeters;

  static double _radians(double degrees) => degrees * math.pi / 180;
}
