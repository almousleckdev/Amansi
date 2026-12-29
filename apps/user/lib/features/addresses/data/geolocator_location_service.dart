import 'package:geolocator/geolocator.dart';
import 'location_permission_status.dart';
import 'lat_lng.dart';
import 'location_service.dart';
import 'location_unavailable.dart';

class GeolocatorLocationService implements LocationService {
  static const _preciseTimeLimit = Duration(seconds: 6);
  static const _networkTimeLimit = Duration(seconds: 6);
  static const _recentAge = Duration(minutes: 5);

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
    final position =
        await _fix(LocationAccuracy.best, _preciseTimeLimit) ??
        await _fix(LocationAccuracy.medium, _networkTimeLimit) ??
        await _recentPosition();
    if (position == null) throw const LocationUnavailable();
    return LatLng(latitude: position.latitude, longitude: position.longitude);
  }

  Future<Position?> _fix(LocationAccuracy accuracy, Duration timeLimit) async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: accuracy, timeLimit: timeLimit),
      );
    } on Exception {
      return null;
    }
  }

  Future<Position?> _recentPosition() async {
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null || DateTime.now().difference(last.timestamp) > _recentAge) return null;
      return last;
    } on Exception {
      return null;
    }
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
