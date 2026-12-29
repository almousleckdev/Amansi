import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

const _target = MapPoint(12.6700, -8.0000);
const _far = MapPoint(12.6400, -8.0000);

void main() {
  late RiderCamera camera;

  setUp(() => camera = RiderCamera());

  bool moves(MapPoint? rider, {MapPoint target = _target, int pins = 2, double inset = 300}) =>
      camera.shouldMove(rider: rider, target: target, pinCount: pins, bottomInset: inset);

  test('moves the first time and then rests while the rider barely moves', () {
    expect(moves(_far), isTrue);
    expect(moves(const MapPoint(12.6401, -8.0000)), isFalse);
    expect(moves(const MapPoint(12.6402, -8.0000)), isFalse);
  });

  test('follows a rider who has moved a good distance', () {
    moves(_far);
    expect(moves(const MapPoint(12.6410, -8.0000)), isTrue);
    expect(moves(const MapPoint(12.6411, -8.0000)), isFalse);
  });

  test('moves when the next stop, the rider, the pins or the free space change', () {
    moves(null);
    expect(moves(_far), isTrue);
    expect(moves(_far, target: const MapPoint(12.6000, -8.0000)), isTrue);
    expect(moves(_far, target: const MapPoint(12.6000, -8.0000), pins: 1), isTrue);
    expect(moves(_far, target: const MapPoint(12.6000, -8.0000), pins: 1, inset: 310), isFalse);
    expect(moves(_far, target: const MapPoint(12.6000, -8.0000), pins: 1, inset: 400), isTrue);
  });

  test('near the stop it only moves closer when the way left has halved', () {
    expect(moves(const MapPoint(12.6600, -8.0000)), isTrue);
    expect(moves(const MapPoint(12.6620, -8.0000)), isFalse);
    expect(moves(const MapPoint(12.6655, -8.0000)), isTrue);
  });
}
