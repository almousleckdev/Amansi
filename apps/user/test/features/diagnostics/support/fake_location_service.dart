import 'package:amansi_location_picker/amansi_location_picker.dart';

class FakeLocationService implements LocationService {
  FakeLocationService({this.permission = LocationPermissionStatus.granted});

  LocationPermissionStatus permission;

  @override
  Future<LocationPermissionStatus> checkPermission() async => permission;

  @override
  Future<LocationPermissionStatus> requestPermission() async => permission;

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LatLng> currentPosition() async => const LatLng(latitude: 12.6392, longitude: -8.0029);

  @override
  Future<void> openAppSettings() async {}
}
