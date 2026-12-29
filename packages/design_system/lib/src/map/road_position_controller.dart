import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'map_geometry.dart';
import 'map_point.dart';
import 'road_match.dart';
import 'road_path.dart';

class RoadPositionController extends ChangeNotifier {
  RoadPositionController({required TickerProvider vsync, required this.glideDuration})
    : _animation = AnimationController(vsync: vsync, duration: glideDuration) {
    _animation.addListener(_onTick);
  }

  static const _onRoadMeters = 40.0;
  static const _minimumTurnMeters = 5.0;
  static const _noiseMeters = 5.0;
  static const _rollBackMeters = 30.0;
  static const _joinMeters = 2.0;
  static const _visibleStepMeters = 0.5;
  static const _doorMeters = 300.0;
  static const _longestDetourFactor = 3.0;
  static const _detourAllowanceMeters = 50.0;

  final Duration glideDuration;
  final AnimationController _animation;

  RoadPath? _road;
  RoadPath? _glideRoad;
  double _fromDistance = 0;
  double _toDistance = 0;
  MapPoint? _from;
  MapPoint? _to;
  MapPoint? _fix;
  MapPoint? _shown;
  List<MapPoint> _given = const [];
  MapPoint? _givenDestination;
  double? _straightBearing;

  bool get hasPosition => _to != null;

  MapPoint? get position {
    final from = _from;
    final to = _to;
    if (from == null || to == null) return null;
    final road = _glideRoad;
    if (road != null) return road.pointAt(_distance);
    return MapGeometry.between(from, to, _animation.value);
  }

  double? get bearing {
    final road = _glideRoad;
    if (road == null) return _straightBearing;
    final along = road.bearingAt(_distance);
    return _toDistance < _fromDistance ? (along + 180) % 360 : along;
  }

  List<MapPoint> get roadAhead {
    final road = _road;
    if (road == null) return const [];
    if (!identical(road, _glideRoad)) return road.points;
    return road.from(_fromDistance < _toDistance ? _fromDistance : _toDistance);
  }

  double get _distance => _fromDistance + (_toDistance - _fromDistance) * _animation.value;

  void setRoad(List<MapPoint> points, {MapPoint? destination}) {
    if (destination == _givenDestination && listEquals(points, _given)) return;
    _given = points;
    _givenDestination = destination;
    final current = _road;
    final road = RoadPath(_toTheDoor(points, destination));
    if (!road.isUsable) {
      if (current != null && destination != null && _endsAt(current, destination)) return;
      _road = null;
    } else if (current == null || !current.covers(road)) {
      _road = road;
    }
  }

  static List<MapPoint> _toTheDoor(List<MapPoint> points, MapPoint? destination) {
    if (points.length < 2 || destination == null) return points;
    final gap = MapGeometry.distanceMeters(points.last, destination);
    return gap < _joinMeters || gap > _doorMeters ? points : [...points, destination];
  }

  static bool _endsAt(RoadPath road, MapPoint destination) =>
      MapGeometry.distanceMeters(road.points.last, destination) <= _onRoadMeters;

  void _onTick() {
    final now = position;
    final shown = _shown;
    if (now == null) return;
    if (shown != null && !_animation.isCompleted && MapGeometry.distanceMeters(shown, now) < _visibleStepMeters) {
      return;
    }
    _shown = now;
    notifyListeners();
  }

  void moveTo(double latitude, double longitude) {
    final target = MapPoint(latitude, longitude);
    final fix = _fix;
    if (fix != null && MapGeometry.distanceMeters(fix, target) < _noiseMeters) return;
    _fix = target;
    final current = position;
    if (current == null) {
      _place(target);
      return;
    }
    if (!_followRoad(current, target)) _goStraight(current, target);
    _animation.forward(from: 0);
  }

  void clear() {
    _animation.stop();
    _from = _to = _fix = _shown = null;
    _glideRoad = null;
    _straightBearing = null;
    notifyListeners();
  }

  void _place(MapPoint target) {
    final road = _road;
    final match = road?.match(target);
    if (road != null && match != null && match.offsetMeters <= _onRoadMeters) {
      _glideRoad = road;
      _fromDistance = _toDistance = match.distanceAlong;
      _from = _to = road.pointAt(match.distanceAlong);
    } else {
      _from = _to = target;
    }
    _animation.value = 1;
  }

  bool _followRoad(MapPoint current, MapPoint target) {
    var road = _road;
    var start = road?.match(current);
    if (road == null || start == null || start.offsetMeters > _onRoadMeters) return false;
    if (start.offsetMeters > _joinMeters) {
      road = RoadPath([current, ...road.from(start.distanceAlong)]);
      start = const RoadMatch(distanceAlong: 0, offsetMeters: 0);
    }
    final end = road.match(target);
    if (end == null || end.offsetMeters > _onRoadMeters) return false;
    final ahead = end.distanceAlong - start.distanceAlong;
    final straight = MapGeometry.distanceMeters(current, target);
    if (ahead.abs() > straight * _longestDetourFactor + _detourAllowanceMeters) return false;
    _fromDistance = start.distanceAlong;
    _toDistance = ahead < 0 && ahead > -_rollBackMeters ? start.distanceAlong : end.distanceAlong;
    _road = _glideRoad = road;
    _from = road.pointAt(_fromDistance);
    _to = road.pointAt(_toDistance);
    return true;
  }

  void _goStraight(MapPoint current, MapPoint target) {
    final heading = bearing;
    _glideRoad = null;
    _from = current;
    _to = target;
    _straightBearing = MapGeometry.distanceMeters(current, target) >= _minimumTurnMeters
        ? MapGeometry.bearingDegrees(current, target)
        : heading;
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }
}
