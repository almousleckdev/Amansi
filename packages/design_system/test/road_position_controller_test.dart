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

  testWidgets('a waiting rider does not move with every small GPS error', (tester) async {
    final rider = buildController()..moveTo(12.6405, -8.0000);
    var moves = 0;
    rider.addListener(() => moves++);
    for (final drift in [0.00002, -0.00002, 0.00003, 0.0]) {
      rider.moveTo(12.6405 + drift, -8.0000 + drift);
      await tester.pump(const Duration(seconds: 1));
    }

    expect(rider.position!.latitude, 12.6405);
    expect(moves, 0);
    rider.dispose();
  });

  testWidgets('many small steps in one direction do move the rider', (tester) async {
    final rider = buildController()..moveTo(12.6405, -8.0000);
    for (var step = 1; step <= 5; step++) {
      rider.moveTo(12.6405 + step * 0.00003, -8.0000);
    }
    await tester.pump();
    await tester.pump(_glide);

    expect(rider.position!.latitude, greaterThan(12.6406));
    rider.dispose();
  });

  testWidgets('does not roll back along the road for a position a little behind', (tester) async {
    final rider = buildController()
      ..setRoad(_road)
      ..moveTo(12.6405, -8.0000)
      ..moveTo(12.64035, -8.0000);
    await tester.pump();
    await tester.pump(_glide);

    expect(rider.position!.latitude, closeTo(12.6405, 0.000001));
    rider.dispose();
  });

  testWidgets('does not jump when a refreshed road starts ahead of the rider', (tester) async {
    final rider = buildController()
      ..setRoad(_road)
      ..moveTo(12.6402, -8.0000)
      ..setRoad(const [MapPoint(12.6404, -8.0000), MapPoint(12.6410, -8.0000), MapPoint(12.6410, -7.9990)])
      ..moveTo(12.6405, -8.0000);

    expect(rider.position!.latitude, closeTo(12.6402, 0.00001));
    rider.dispose();
  });

  testWidgets('joins a different road from where the rider is', (tester) async {
    final rider = buildController()
      ..setRoad(_road)
      ..moveTo(12.6404, -8.0000)
      ..setRoad(const [MapPoint(12.6404, -7.9998), MapPoint(12.6404, -7.9980)])
      ..moveTo(12.6404, -7.9990);

    expect(rider.position!.longitude, closeTo(-8.0000, 0.00001));
    await tester.pump();
    await tester.pump(_glide);
    expect(rider.position!.longitude, closeTo(-7.9990, 0.00001));
    expect(rider.bearing, closeTo(90, 1));
    rider.dispose();
  });

  testWidgets('keeps the road when one refresh came without it', (tester) async {
    final rider = buildController()
      ..setRoad(_road, destination: _road.last)
      ..moveTo(12.6405, -8.0000)
      ..setRoad(const [], destination: _road.last);

    expect(rider.roadAhead, isNotEmpty);
    rider.setRoad(const [], destination: const MapPoint(12.7000, -8.1000));
    expect(rider.roadAhead, isEmpty);
    rider.dispose();
  });

  testWidgets('the road reaches the door and not only the nearest street', (tester) async {
    const door = MapPoint(12.6413, -7.9990);
    final rider = buildController()..setRoad(_road, destination: door);

    expect(rider.roadAhead.last, door);
    rider.dispose();
  });
}
