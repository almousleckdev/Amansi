import 'package:rider_app/core/location/geo_position.dart';
import 'package:rider_app/core/location/location_permission_status.dart';
import 'package:rider_app/core/location/location_service.dart';

class FakeLocationService implements LocationService {
  LocationPermissionStatus permission = LocationPermissionStatus.granted;
  LocationPermissionStatus permissionAfterRequest = LocationPermissionStatus.granted;
  bool serviceEnabled = true;
  GeoPosition position = const GeoPosition(latitude: 12.64, longitude: -8.0);
  int requests = 0;
  int settingsOpened = 0;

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
  Future<GeoPosition> currentPosition() async => position;

  @override
  Future<void> openAppSettings() async => settingsOpened++;
}
