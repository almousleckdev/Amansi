import 'package:flutter/widgets.dart';

class SmoothPositionController extends ChangeNotifier {
  SmoothPositionController({required TickerProvider vsync, this.glideDuration = const Duration(milliseconds: 1800)})
    : _animation = AnimationController(vsync: vsync, duration: glideDuration) {
    _animation.addListener(_onFrame);
  }

  final Duration glideDuration;
  final AnimationController _animation;

  double _fromLatitude = 0;
  double _fromLongitude = 0;
  double _toLatitude = 0;
  double _toLongitude = 0;
  bool _placed = false;

  bool get hasPosition => _placed;

  double get latitude => _fromLatitude + (_toLatitude - _fromLatitude) * _animation.value;

  double get longitude => _fromLongitude + (_toLongitude - _fromLongitude) * _animation.value;

  void moveTo(double latitude, double longitude) {
    if (!_placed) {
      _placed = true;
      _fromLatitude = _toLatitude = latitude;
      _fromLongitude = _toLongitude = longitude;
      _animation.value = 1;
      notifyListeners();
      return;
    }
    if (latitude == _toLatitude && longitude == _toLongitude) return;
    _fromLatitude = this.latitude;
    _fromLongitude = this.longitude;
    _toLatitude = latitude;
    _toLongitude = longitude;
    _animation.forward(from: 0);
  }

  void clear() {
    _placed = false;
    _animation.stop();
    notifyListeners();
  }

  void _onFrame() => notifyListeners();

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }
}
