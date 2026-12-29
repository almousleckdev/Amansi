import 'map_framing.dart';
import 'map_geometry.dart';
import 'map_point.dart';

class RiderCamera {
  static const _stepMeters = 60.0;
  static const _sameStopMeters = 1.0;
  static const _insetStep = 40.0;
  static const _closer = 0.5;
  static const _further = 1.25;

  bool _placed = false;
  MapPoint? _rider;
  MapPoint? _target;
  int _pinCount = 0;
  double _bottomInset = 0;

  bool shouldMove({
    required MapPoint? rider,
    required MapPoint? target,
    required int pinCount,
    required double bottomInset,
  }) {
    final moves =
        !_placed ||
        pinCount != _pinCount ||
        (bottomInset - _bottomInset).abs() > _insetStep ||
        _isAnotherStop(target) ||
        _riderNeedsIt(rider, target);
    if (!moves) return false;
    _placed = true;
    _rider = rider;
    _target = target;
    _pinCount = pinCount;
    _bottomInset = bottomInset;
    return true;
  }

  bool _isAnotherStop(MapPoint? target) {
    final before = _target;
    if (before == null || target == null) return before != target;
    return MapGeometry.distanceMeters(before, target) > _sameStopMeters;
  }

  bool _riderNeedsIt(MapPoint? rider, MapPoint? target) {
    final before = _rider;
    if (before == null || rider == null) return before != rider;
    if (MapGeometry.distanceMeters(before, rider) < _stepMeters) return false;
    if (target == null) return true;
    final wayBefore = MapGeometry.distanceMeters(before, target);
    final wayLeft = MapGeometry.distanceMeters(rider, target);
    if (wayLeft > MapFraming.followBeyondMeters || wayBefore > MapFraming.followBeyondMeters) return true;
    return wayLeft < wayBefore * _closer || wayLeft > wayBefore * _further;
  }
}
