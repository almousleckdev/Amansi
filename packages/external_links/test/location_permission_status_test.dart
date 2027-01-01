import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  test('every answer of the phone has one meaning in the apps', () {
    expect(LocationPermissionStatus.of(LocationPermission.always), LocationPermissionStatus.granted);
    expect(LocationPermissionStatus.of(LocationPermission.whileInUse), LocationPermissionStatus.granted);
    expect(LocationPermissionStatus.of(LocationPermission.denied), LocationPermissionStatus.denied);
    expect(LocationPermissionStatus.of(LocationPermission.deniedForever), LocationPermissionStatus.deniedForever);
    expect(LocationPermissionStatus.of(LocationPermission.unableToDetermine), LocationPermissionStatus.notRequested);
  });
}
