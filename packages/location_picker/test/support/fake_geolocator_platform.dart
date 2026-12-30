import 'dart:async';

import 'package:geolocator/geolocator.dart';

class FakeGeolocatorPlatform extends GeolocatorPlatform {
  final Map<LocationAccuracy, double> answers = {};
  final List<LocationAccuracy> asked = [];
  Position? lastKnown;

  Position positionAt(double latitude, {Duration age = Duration.zero}) => Position(
    latitude: latitude,
    longitude: -8,
    timestamp: DateTime.now().subtract(age),
    accuracy: 10,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) async {
    final accuracy = locationSettings!.accuracy;
    asked.add(accuracy);
    final latitude = answers[accuracy];
    if (latitude == null) throw TimeoutException('no fix');
    return positionAt(latitude);
  }

  @override
  Future<Position?> getLastKnownPosition({bool forceLocationManager = false}) async => lastKnown;
}
