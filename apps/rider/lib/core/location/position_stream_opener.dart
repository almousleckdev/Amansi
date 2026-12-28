import 'background_tracking_notice.dart';
import 'geo_position.dart';
import 'tracking_mode.dart';

typedef PositionStreamOpener =
    Stream<GeoPosition> Function(TrackingMode mode, BackgroundTrackingNotice? backgroundNotice);
