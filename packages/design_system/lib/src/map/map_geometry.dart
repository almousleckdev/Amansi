import 'dart:math' as math;

import 'map_point.dart';

class MapGeometry {
  const MapGeometry._();

  static const metersPerDegree = 111320.0;

  static double eastMeters(MapPoint from, MapPoint to) =>
      (to.longitude - from.longitude) * metersPerDegree * math.cos(from.latitude * math.pi / 180);

  static double northMeters(MapPoint from, MapPoint to) => (to.latitude - from.latitude) * metersPerDegree;

  static double distanceMeters(MapPoint from, MapPoint to) {
    final east = eastMeters(from, to);
    final north = northMeters(from, to);
    return math.sqrt(east * east + north * north);
  }

  static double bearingDegrees(MapPoint from, MapPoint to) =>
      (math.atan2(eastMeters(from, to), northMeters(from, to)) * 180 / math.pi + 360) % 360;

  static MapPoint between(MapPoint from, MapPoint to, double fraction) => MapPoint(
    from.latitude + (to.latitude - from.latitude) * fraction,
    from.longitude + (to.longitude - from.longitude) * fraction,
  );
}
