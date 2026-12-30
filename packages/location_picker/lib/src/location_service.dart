import 'location_permission_status.dart';
import 'lat_lng.dart';

abstract class LocationService {
  Future<LocationPermissionStatus> checkPermission();
  Future<LocationPermissionStatus> requestPermission();
  Future<bool> isLocationServiceEnabled();
  Future<LatLng> currentPosition();
  Future<void> openAppSettings();
}
