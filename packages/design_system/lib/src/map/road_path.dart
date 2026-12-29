import 'map_geometry.dart';
import 'map_point.dart';
import 'road_match.dart';

class RoadPath {
  RoadPath(this.points) : _distances = _cumulative(points);

  static const _turnMeters = 8.0;
  static const _sameRoadMeters = 12.0;

  final List<MapPoint> points;
  final List<double> _distances;

  bool get isUsable => points.length > 1 && length > 0;

  double get length => _distances.isEmpty ? 0 : _distances.last;

  static List<double> _cumulative(List<MapPoint> points) {
    final distances = <double>[];
    var total = 0.0;
    for (var index = 0; index < points.length; index++) {
      if (index > 0) total += MapGeometry.distanceMeters(points[index - 1], points[index]);
      distances.add(total);
    }
    return distances;
  }

  RoadMatch? match(MapPoint point) {
    RoadMatch? best;
    for (var index = 1; index < points.length; index++) {
      final start = points[index - 1];
      final end = points[index];
      final east = MapGeometry.eastMeters(start, end);
      final north = MapGeometry.northMeters(start, end);
      final squared = east * east + north * north;
      if (squared == 0) continue;
      final along = MapGeometry.eastMeters(start, point) * east + MapGeometry.northMeters(start, point) * north;
      final fraction = (along / squared).clamp(0.0, 1.0);
      final offset = MapGeometry.distanceMeters(point, MapGeometry.between(start, end, fraction));
      if (best != null && offset >= best.offsetMeters) continue;
      best = RoadMatch(
        distanceAlong: _distances[index - 1] + (_distances[index] - _distances[index - 1]) * fraction,
        offsetMeters: offset,
      );
    }
    return best;
  }

  MapPoint pointAt(double distance) {
    if (distance <= 0) return points.first;
    for (var index = 1; index < points.length; index++) {
      if (distance > _distances[index]) continue;
      final span = _distances[index] - _distances[index - 1];
      if (span == 0) continue;
      return MapGeometry.between(points[index - 1], points[index], (distance - _distances[index - 1]) / span);
    }
    return points.last;
  }

  List<MapPoint> from(double distance) => [
    pointAt(distance),
    for (var index = 0; index < points.length; index++)
      if (_distances[index] > distance) points[index],
  ];

  bool covers(RoadPath other) =>
      MapGeometry.distanceMeters(points.last, other.points.last) <= _sameRoadMeters &&
      other.points.every((point) => (match(point)?.offsetMeters ?? double.infinity) <= _sameRoadMeters);

  double bearingAt(double distance) {
    final from = (distance - _turnMeters).clamp(0.0, length);
    final to = (distance + _turnMeters).clamp(0.0, length);
    return MapGeometry.bearingDegrees(pointAt(from), pointAt(to));
  }
}
