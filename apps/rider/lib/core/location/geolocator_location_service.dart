import 'package:geolocator/geolocator.dart';

import 'geo_position.dart';
import 'location_permission_status.dart';
import 'location_service.dart';

class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  static const _distanceFilterMeters = 5;

  @override
  Future<LocationPermissionStatus> checkPermission() async => _map(await Geolocator.checkPermission());

  @override
  Future<LocationPermissionStatus> requestPermission() async => _map(await Geolocator.requestPermission());

  @override
  Future<bool> isLocationServiceEnabled() => Geolocator.isLocationServiceEnabled();

  @override
  Future<GeoPosition> currentPosition() async {
    final position = await Geolocator.getCurrentPosition();
    return GeoPosition(latitude: position.latitude, longitude: position.longitude);
  }

  @override
  Stream<GeoPosition> positionStream() =>
      Geolocator.getPositionStream(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: _distanceFilterMeters),
      ).map((position) => GeoPosition(latitude: position.latitude, longitude: position.longitude));

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  LocationPermissionStatus _map(LocationPermission permission) => switch (permission) {
    LocationPermission.always || LocationPermission.whileInUse => LocationPermissionStatus.granted,
    LocationPermission.denied => LocationPermissionStatus.denied,
    LocationPermission.deniedForever => LocationPermissionStatus.deniedForever,
    LocationPermission.unableToDetermine => LocationPermissionStatus.notRequested,
  };
}
