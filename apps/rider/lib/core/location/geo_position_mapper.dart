import 'package:geolocator/geolocator.dart';

import 'geo_position.dart';

class GeoPositionMapper {
  const GeoPositionMapper._();

  static GeoPosition fromPosition(Position position) => GeoPosition(
    latitude: position.latitude,
    longitude: position.longitude,
    accuracyMeters: position.accuracy,
    recordedAt: position.timestamp,
    speedMetersPerSecond: position.speed >= 0 ? position.speed : null,
    headingDegrees: position.heading >= 0 && position.heading <= 360 ? position.heading : null,
    isMocked: position.isMocked,
  );
}
