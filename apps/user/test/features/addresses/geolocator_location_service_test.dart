import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:user_app/features/addresses/data/geolocator_location_service.dart';
import 'package:user_app/features/addresses/data/location_unavailable.dart';

import 'support/fake_geolocator_platform.dart';

void main() {
  late FakeGeolocatorPlatform platform;
  late GeolocatorPlatform original;

  setUp(() {
    original = GeolocatorPlatform.instance;
    platform = FakeGeolocatorPlatform();
    GeolocatorPlatform.instance = platform;
  });

  tearDown(() => GeolocatorPlatform.instance = original);

  test('uses the precise position when the phone finds it', () async {
    platform.answers[LocationAccuracy.best] = 12.65;

    expect((await GeolocatorLocationService().currentPosition()).latitude, 12.65);
    expect(platform.asked, [LocationAccuracy.best]);
  });

  test('falls back to the network position indoors, where the precise one is not found', () async {
    platform.answers[LocationAccuracy.medium] = 12.66;

    expect((await GeolocatorLocationService().currentPosition()).latitude, 12.66);
  });

  test('uses a position the phone found moments ago when it cannot find a new one', () async {
    platform.lastKnown = platform.positionAt(12.67, age: const Duration(minutes: 1));

    expect((await GeolocatorLocationService().currentPosition()).latitude, 12.67);
  });

  test('refuses an old position, which may be another part of town', () async {
    platform.lastKnown = platform.positionAt(12.67, age: const Duration(hours: 1));

    await expectLater(GeolocatorLocationService().currentPosition(), throwsA(isA<LocationUnavailable>()));
  });
}
