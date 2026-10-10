import 'package:user_app/features/addresses/data/lat_lng.dart';
import 'package:user_app/features/addresses/data/location_permission_status.dart';
import 'package:user_app/features/addresses/data/location_service.dart';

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
