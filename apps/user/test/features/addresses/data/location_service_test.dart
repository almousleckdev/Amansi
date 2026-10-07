import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:user_app/features/addresses/data/location_permission_status.dart';
import 'package:user_app/features/addresses/data/lat_lng.dart';
import 'package:user_app/features/addresses/data/geolocator_location_service.dart';

void main() {
  test('LatLng exposes the coordinates it was built with', () {
    const point = LatLng(latitude: 12.6392, longitude: -8.0029);

    expect(point.latitude, 12.6392);
    expect(point.longitude, -8.0029);
  });

  test('GeolocatorLocationService maps every geolocator permission to LocationPermissionStatus', () {
    final service = GeolocatorLocationService();

    expect(service.mapPermissionForTest(LocationPermission.always), LocationPermissionStatus.granted);
    expect(service.mapPermissionForTest(LocationPermission.whileInUse), LocationPermissionStatus.granted);
    expect(service.mapPermissionForTest(LocationPermission.denied), LocationPermissionStatus.denied);
    expect(service.mapPermissionForTest(LocationPermission.deniedForever), LocationPermissionStatus.deniedForever);
    expect(service.mapPermissionForTest(LocationPermission.unableToDetermine), LocationPermissionStatus.notRequested);
  });
}
