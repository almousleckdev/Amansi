import 'package:flutter/widgets.dart';

import 'map_geometry.dart';
import 'map_point.dart';
import 'road_path.dart';

class RoadPositionController extends ChangeNotifier {
  RoadPositionController({required TickerProvider vsync, required this.glideDuration})
    : _animation = AnimationController(vsync: vsync, duration: glideDuration) {
    _animation.addListener(notifyListeners);
  }

  static const _onRoadMeters = 40.0;
  static const _minimumTurnMeters = 5.0;
  static const _longestDetourFactor = 3.0;
  static const _detourAllowanceMeters = 50.0;

  final Duration glideDuration;
  final AnimationController _animation;

  RoadPath? _road;
  RoadPath? _previousRoad;
  RoadPath? _glideRoad;
  double _fromDistance = 0;
  double _toDistance = 0;
  MapPoint? _from;
  MapPoint? _to;
  MapPoint? _fix;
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

  void setRoad(List<MapPoint> points) {
    final road = RoadPath(points);
    _previousRoad = _road;
    _road = road.isUsable ? road : null;
  }

  void moveTo(double latitude, double longitude) {
    final target = MapPoint(latitude, longitude);
    final fix = _fix;
    if (fix != null && fix.latitude == latitude && fix.longitude == longitude) return;
    _fix = target;
    final current = position;
    if (current == null) {
      _place(target);
      return;
    }
    final glided = _followRoad(_road, current, target) || _followRoad(_previousRoad, current, target);
    if (!glided) _goStraight(current, target);
    _animation.forward(from: 0);
  }

  void clear() {
    _animation.stop();
    _from = _to = _fix = null;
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

  bool _followRoad(RoadPath? road, MapPoint current, MapPoint target) {
    final start = road?.match(current);
    final end = road?.match(target);
    if (road == null || start == null || end == null) return false;
    if (start.offsetMeters > _onRoadMeters || end.offsetMeters > _onRoadMeters) return false;
    final travelled = (end.distanceAlong - start.distanceAlong).abs();
    final straight = MapGeometry.distanceMeters(current, target);
    if (travelled > straight * _longestDetourFactor + _detourAllowanceMeters) return false;
    if (travelled < _minimumTurnMeters && end.distanceAlong < start.distanceAlong) {
      _fromDistance = _toDistance = start.distanceAlong;
    } else {
      _fromDistance = start.distanceAlong;
      _toDistance = end.distanceAlong;
    }
    _glideRoad = road;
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
