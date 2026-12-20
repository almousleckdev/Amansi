import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:rider_app/core/location/geo_position_mapper.dart';

Position position({
  double accuracy = 8,
  double speed = 5,
  double heading = 90,
  bool mocked = false,
  DateTime? timestamp,
}) => Position(
  latitude: 12.64,
  longitude: -8.0,
  timestamp: timestamp ?? DateTime.utc(2026, 9, 26, 12),
  accuracy: accuracy,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: heading,
  headingAccuracy: 0,
  speed: speed,
  speedAccuracy: 0,
  isMocked: mocked,
);

void main() {
  test('keeps the coordinates, the accuracy and the time of the fix reported by the phone', () {
    final mapped = GeoPositionMapper.fromPosition(position(accuracy: 12.5));

    expect(mapped.latitude, 12.64);
    expect(mapped.longitude, -8.0);
    expect(mapped.accuracyMeters, 12.5);
    expect(mapped.recordedAt, DateTime.utc(2026, 9, 26, 12));
  });

  test('keeps the speed and the heading when the phone knows them', () {
    final mapped = GeoPositionMapper.fromPosition(position(speed: 7.5, heading: 270));

    expect(mapped.speedMetersPerSecond, 7.5);
    expect(mapped.headingDegrees, 270);
  });

  test('a speed or a heading the phone does not know is left out', () {
    final mapped = GeoPositionMapper.fromPosition(position(speed: -1, heading: -1));

    expect(mapped.speedMetersPerSecond, isNull);
    expect(mapped.headingDegrees, isNull);
  });

  test('a heading outside a circle is left out', () {
    expect(GeoPositionMapper.fromPosition(position(heading: 361)).headingDegrees, isNull);
    expect(GeoPositionMapper.fromPosition(position(heading: 360)).headingDegrees, 360);
    expect(GeoPositionMapper.fromPosition(position(heading: 0)).headingDegrees, 0);
  });

  test('a stationary phone reports a speed of zero', () {
    expect(GeoPositionMapper.fromPosition(position(speed: 0)).speedMetersPerSecond, 0);
  });

  test('the simulated flag of the phone is kept', () {
    expect(GeoPositionMapper.fromPosition(position(mocked: true)).isMocked, isTrue);
    expect(GeoPositionMapper.fromPosition(position()).isMocked, isFalse);
  });
}
