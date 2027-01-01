import 'package:amansi_external_links/amansi_external_links.dart';
import 'background_tracking_notice.dart';
import 'geo_position.dart';
import 'tracking_mode.dart';

abstract interface class LocationService {
  Future<LocationPermissionStatus> checkPermission();

  Future<LocationPermissionStatus> requestPermission();

  Future<bool> isLocationServiceEnabled();

  Future<GeoPosition> currentPosition();

  Stream<GeoPosition> positionStream({required TrackingMode mode, BackgroundTrackingNotice? backgroundNotice});

  Future<void> openAppSettings();
}
