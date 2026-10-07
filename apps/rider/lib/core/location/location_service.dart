import 'geo_position.dart';
import 'location_permission_status.dart';

abstract interface class LocationService {
  Future<LocationPermissionStatus> checkPermission();

  Future<LocationPermissionStatus> requestPermission();

  Future<bool> isLocationServiceEnabled();

  Future<GeoPosition> currentPosition();

  Stream<GeoPosition> positionStream();

  Future<void> openAppSettings();
}
