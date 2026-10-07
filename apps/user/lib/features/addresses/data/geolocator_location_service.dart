import 'package:geolocator/geolocator.dart';
import 'location_permission_status.dart';
import 'lat_lng.dart';
import 'location_service.dart';

class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationPermissionStatus> checkPermission() async {
    return _mapPermission(await Geolocator.checkPermission());
  }

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    return _mapPermission(await Geolocator.requestPermission());
  }

  @override
  Future<bool> isLocationServiceEnabled() => Geolocator.isLocationServiceEnabled();

  @override
  Future<LatLng> currentPosition() async {
    final position = await Geolocator.getCurrentPosition();
    return LatLng(latitude: position.latitude, longitude: position.longitude);
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  LocationPermissionStatus _mapPermission(LocationPermission permission) {
    switch (permission) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return LocationPermissionStatus.granted;
      case LocationPermission.denied:
        return LocationPermissionStatus.denied;
      case LocationPermission.deniedForever:
        return LocationPermissionStatus.deniedForever;
      case LocationPermission.unableToDetermine:
        return LocationPermissionStatus.notRequested;
    }
  }

  LocationPermissionStatus mapPermissionForTest(LocationPermission permission) => _mapPermission(permission);
}
