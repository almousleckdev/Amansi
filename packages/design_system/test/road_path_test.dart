import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

const _start = MapPoint(12.6400, -8.0000);
const _corner = MapPoint(12.6410, -8.0000);
const _end = MapPoint(12.6410, -7.9990);

void main() {
  final road = RoadPath(const [_start, _corner, _end]);

  test('places a slightly wrong position back on the road', () {
    final match = road.match(const MapPoint(12.6405, -7.9999))!;

    expect(match.offsetMeters, closeTo(10.9, 0.5));
    expect(road.pointAt(match.distanceAlong).longitude, closeTo(-8.0000, 0.0000001));
    expect(road.pointAt(match.distanceAlong).latitude, closeTo(12.6405, 0.0000001));
  });

  test('says how far a position is from the road', () {
    expect(road.match(const MapPoint(12.6405, -8.0050))!.offsetMeters, greaterThan(500));
  });

  test('points north on the first street and east after the right turn', () {
    expect(road.bearingAt(50), closeTo(0, 0.5));
    expect(road.bearingAt(road.length - 30), closeTo(90, 0.5));
  });

  test('turns gradually at the corner', () {
    final corner = road.match(_corner)!.distanceAlong;

    expect(road.bearingAt(corner), closeTo(45, 2));
  });

  test('gives only the road that is still ahead', () {
    final ahead = road.from(road.match(const MapPoint(12.6405, -8.0000))!.distanceAlong);

    expect(ahead, hasLength(3));
    expect(ahead.first.latitude, closeTo(12.6405, 0.0000001));
    expect(ahead.last, _end);
  });

  test('a road of one point is not usable', () {
    expect(RoadPath(const [_start]).isUsable, isFalse);
    expect(RoadPath(const []).match(_start), isNull);
  });
}
