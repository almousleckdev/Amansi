import 'package:amansi_external_links/amansi_external_links.dart';
import 'lat_lng.dart';

abstract class LocationService {
  Future<LocationPermissionStatus> checkPermission();
  Future<LocationPermissionStatus> requestPermission();
  Future<bool> isLocationServiceEnabled();
  Future<LatLng> currentPosition();
  Future<void> openAppSettings();
}
