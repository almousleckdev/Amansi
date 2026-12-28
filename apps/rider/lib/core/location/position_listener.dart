import 'dart:async';

import 'background_tracking_notice.dart';
import 'geo_position.dart';
import 'tracking_mode.dart';

class PositionListener {
  PositionListener({required this.mode, required this.backgroundNotice});

  final TrackingMode mode;
  final BackgroundTrackingNotice? backgroundNotice;
  final StreamController<GeoPosition> positions = StreamController<GeoPosition>();

  bool get tracksInBackground => backgroundNotice != null;
}
