import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/data/lat_lng.dart';
import 'package:user_app/features/addresses/data/location_permission_status.dart';
import 'package:user_app/features/addresses/data/location_service.dart';
import 'package:user_app/features/addresses/data/location_unavailable.dart';
import 'package:user_app/features/addresses/presentation/providers/current_device_location_provider.dart';

class _FakeLocationService implements LocationService {
  _FakeLocationService({
    this.permission = LocationPermissionStatus.notRequested,
    this.answerToRequest = LocationPermissionStatus.granted,
    this.serviceEnabled = true,
    this.positionThrows = false,
  });

  static const _position = LatLng(latitude: 12.65, longitude: -7.99);

  LocationPermissionStatus permission;
  final LocationPermissionStatus answerToRequest;
  final bool serviceEnabled;
  final bool positionThrows;
  int requestPermissionCallCount = 0;

  @override
  Future<LocationPermissionStatus> checkPermission() async => permission;

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    requestPermissionCallCount++;
    permission = answerToRequest;
    return permission;
  }

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LatLng> currentPosition() async {
    if (positionThrows) throw StateError('location unavailable');
    return _position;
  }

  @override
  Future<void> openAppSettings() async {}
}

void main() {
  test('asks for permission and returns the GPS position when none was requested yet', () async {
    final locationService = _FakeLocationService();
    final container = ProviderContainer(overrides: [locationServiceProvider.overrideWithValue(locationService)]);
    addTearDown(container.dispose);

    final result = await container.read(currentDeviceLocationProvider.future);

    expect(locationService.requestPermissionCallCount, 1);
    expect(result?.latitude, 12.65);
    expect(result?.longitude, -7.99);
  });

  test('returns null without asking again when permission was already denied', () async {
    final locationService = _FakeLocationService(permission: LocationPermissionStatus.deniedForever);
    final container = ProviderContainer(overrides: [locationServiceProvider.overrideWithValue(locationService)]);
    addTearDown(container.dispose);

    final result = await container.read(currentDeviceLocationProvider.future);

    expect(locationService.requestPermissionCallCount, 0);
    expect(result, isNull);
  });

  test('returns null when GPS is disabled', () async {
    final locationService = _FakeLocationService(serviceEnabled: false);
    final container = ProviderContainer(overrides: [locationServiceProvider.overrideWithValue(locationService)]);
    addTearDown(container.dispose);

    final result = await container.read(currentDeviceLocationProvider.future);

    expect(result, isNull);
  });

  test('says the position is unavailable when the phone cannot find it', () async {
    final locationService = _FakeLocationService(permission: LocationPermissionStatus.granted, positionThrows: true);
    final container = ProviderContainer(overrides: [locationServiceProvider.overrideWithValue(locationService)]);
    addTearDown(container.dispose);

    await expectLater(container.read(currentDeviceLocationProvider.future), throwsA(isA<LocationUnavailable>()));
  });

  test('refreshing never asks for the permission again', () async {
    final locationService = _FakeLocationService(answerToRequest: LocationPermissionStatus.denied);
    final container = ProviderContainer(overrides: [locationServiceProvider.overrideWithValue(locationService)]);
    addTearDown(container.dispose);
    container.listen(currentDeviceLocationProvider, (_, _) {});
    await container.read(currentDeviceLocationProvider.future);

    await container.read(currentDeviceLocationProvider.notifier).refresh();

    expect(locationService.requestPermissionCallCount, 1);
  });

  test('returns null when the user refuses the permission request', () async {
    final locationService = _FakeLocationService(answerToRequest: LocationPermissionStatus.denied);
    final container = ProviderContainer(overrides: [locationServiceProvider.overrideWithValue(locationService)]);
    addTearDown(container.dispose);

    final result = await container.read(currentDeviceLocationProvider.future);

    expect(result, isNull);
  });
}
