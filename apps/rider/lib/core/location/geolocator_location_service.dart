import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'background_tracking_notice.dart';
import 'geo_position.dart';
import 'geo_position_mapper.dart';
import 'geolocator_location_settings.dart';
import 'location_permission_status.dart';
import 'location_service.dart';
import 'shared_position_stream.dart';
import 'tracking_mode.dart';

class GeolocatorLocationService implements LocationService {
  GeolocatorLocationService();

  final SharedPositionStream _positions = SharedPositionStream(_openStream);

  @override
  Future<LocationPermissionStatus> checkPermission() async => _map(await Geolocator.checkPermission());

  @override
  Future<LocationPermissionStatus> requestPermission() async => _map(await Geolocator.requestPermission());

  @override
  Future<bool> isLocationServiceEnabled() => Geolocator.isLocationServiceEnabled();

  @override
  Future<GeoPosition> currentPosition() async => GeoPositionMapper.fromPosition(
    await Geolocator.getCurrentPosition(locationSettings: GeolocatorLocationSettings.current()),
  );

  @override
  Stream<GeoPosition> positionStream({required TrackingMode mode, BackgroundTrackingNotice? backgroundNotice}) =>
      _positions.listen(mode: mode, backgroundNotice: backgroundNotice);

  static Stream<GeoPosition> _openStream(TrackingMode mode, BackgroundTrackingNotice? backgroundNotice) =>
      Geolocator.getPositionStream(
        locationSettings: GeolocatorLocationSettings.stream(
          platform: defaultTargetPlatform,
          mode: mode,
          backgroundNotice: backgroundNotice,
        ),
      ).map(GeoPositionMapper.fromPosition);

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  LocationPermissionStatus _map(LocationPermission permission) => switch (permission) {
    LocationPermission.always || LocationPermission.whileInUse => LocationPermissionStatus.granted,
    LocationPermission.denied => LocationPermissionStatus.denied,
    LocationPermission.deniedForever => LocationPermissionStatus.deniedForever,
    LocationPermission.unableToDetermine => LocationPermissionStatus.notRequested,
  };
}
