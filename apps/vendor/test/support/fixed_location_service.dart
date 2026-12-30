import 'package:amansi_location_picker/amansi_location_picker.dart';

class FixedLocationService implements LocationService {
  int settingsOpened = 0;

  static const position = LatLng(latitude: 12.61, longitude: -7.97);

  @override
  Future<LocationPermissionStatus> checkPermission() async => LocationPermissionStatus.granted;

  @override
  Future<LocationPermissionStatus> requestPermission() async => LocationPermissionStatus.granted;

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LatLng> currentPosition() async => position;

  @override
  Future<void> openAppSettings() async => settingsOpened++;
}
