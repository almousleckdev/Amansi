import 'dart:async';

import 'package:rider_app/core/location/tracking_mode.dart';
import 'package:rider_app/core/location/background_tracking_notice.dart';
import 'package:rider_app/core/location/geo_position.dart';
import 'package:rider_app/core/location/location_permission_status.dart';
import 'package:rider_app/core/location/location_service.dart';

import 'rider_test_app.dart';

class FakeLocationService implements LocationService {
  LocationPermissionStatus permission = LocationPermissionStatus.granted;
  LocationPermissionStatus permissionAfterRequest = LocationPermissionStatus.granted;
  bool serviceEnabled = true;
  GeoPosition position = fixAt(12.64, -8.0);
  Object? currentPositionError;
  Object? streamStartError;
  int requests = 0;
  int settingsOpened = 0;
  int streamStarts = 0;
  int samples = 0;
  BackgroundTrackingNotice? lastNotice;
  TrackingMode? lastMode;

  @override
  Future<LocationPermissionStatus> checkPermission() async => permission;

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    requests++;
    permission = permissionAfterRequest;
    return permission;
  }

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<GeoPosition> currentPosition() async {
    final error = currentPositionError;
    if (error != null) throw error;
    samples++;
    return GeoPosition(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyMeters: position.accuracyMeters,
      recordedAt: position.recordedAt.add(Duration(seconds: samples)),
      isMocked: position.isMocked,
    );
  }

  StreamController<GeoPosition> positions = StreamController<GeoPosition>.broadcast();

  @override
  Stream<GeoPosition> positionStream({required TrackingMode mode, BackgroundTrackingNotice? backgroundNotice}) {
    final error = streamStartError;
    if (error != null) throw error;
    streamStarts++;
    lastMode = mode;
    lastNotice = backgroundNotice;
    return positions.stream;
  }

  @override
  Future<void> openAppSettings() async => settingsOpened++;
}

GeoPosition fixAt(
  double latitude,
  double longitude, {
  double accuracy = 5,
  int second = 0,
  bool mocked = false,
  double? speed,
  double? heading,
}) => GeoPosition(
  latitude: latitude,
  longitude: longitude,
  accuracyMeters: accuracy,
  recordedAt: testNow.add(Duration(seconds: second)),
  speedMetersPerSecond: speed,
  headingDegrees: heading,
  isMocked: mocked,
);
