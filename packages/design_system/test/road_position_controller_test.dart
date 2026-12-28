import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

const _road = [MapPoint(12.6400, -8.0000), MapPoint(12.6410, -8.0000), MapPoint(12.6410, -7.9990)];
const _glide = Duration(seconds: 4);

void main() {
  RoadPositionController buildController() => RoadPositionController(vsync: const TestVSync(), glideDuration: _glide);

  testWidgets('goes round the corner instead of cutting across the houses', (tester) async {
    final rider = buildController()
      ..setRoad(_road)
      ..moveTo(12.6405, -8.0000)
      ..moveTo(12.6410, -7.9995);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(rider.position!.longitude, closeTo(-8.0000, 0.000001));
    expect(rider.bearing, closeTo(0, 1));

    await tester.pump(const Duration(seconds: 3));
    expect(rider.position!.latitude, closeTo(12.6410, 0.000001));
    expect(rider.position!.longitude, closeTo(-7.9995, 0.000001));
    expect(rider.bearing, closeTo(90, 1));
    rider.dispose();
  });

  testWidgets('stays on the road when the phone position is a few metres off', (tester) async {
    final rider = buildController()
      ..setRoad(_road)
      ..moveTo(12.6405, -7.9999);

    expect(rider.position!.longitude, closeTo(-8.0000, 0.000001));
    rider.dispose();
  });

  testWidgets('goes straight and points the right way when the rider left the road', (tester) async {
    final rider = buildController()
      ..setRoad(_road)
      ..moveTo(12.6405, -8.0000)
      ..moveTo(12.6405, -8.0050);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(rider.position!.longitude, closeTo(-8.0025, 0.0001));
    expect(rider.bearing, closeTo(270, 1));
    rider.dispose();
  });

  testWidgets('keeps the movement smooth when a new road replaces the old one', (tester) async {
    final rider = buildController()
      ..setRoad(_road)
      ..moveTo(12.6402, -8.0000)
      ..setRoad(const [MapPoint(12.6409, -8.0000), MapPoint(12.6410, -8.0000), MapPoint(12.6410, -7.9990)])
      ..moveTo(12.6409, -8.0000);

    expect(rider.position!.latitude, closeTo(12.6402, 0.00001));
    await tester.pump();
    await tester.pump(_glide);
    expect(rider.position!.latitude, closeTo(12.6409, 0.00001));
    rider.dispose();
  });

  testWidgets('does not spin backwards when a stopped rider drifts', (tester) async {
    final rider = buildController()
      ..setRoad(_road)
      ..moveTo(12.6405, -8.0000)
      ..moveTo(12.64048, -8.0000);
    await tester.pump();
    await tester.pump(_glide);

    expect(rider.bearing, closeTo(0, 1));
    rider.dispose();
  });

  testWidgets('has no position after it is cleared', (tester) async {
    final rider = buildController()
      ..moveTo(12.64, -8.0)
      ..clear();

    expect(rider.hasPosition, isFalse);
    expect(rider.position, isNull);
    expect(rider.bearing, isNull);
    rider.dispose();
  });
}
