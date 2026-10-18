import '../../../core/location/geo_position.dart';

class LocationFixJson {
  const LocationFixJson._();

  static Map<String, Object> of(GeoPosition fix) => {
    'latitude': fix.latitude,
    'longitude': fix.longitude,
    'accuracyMeters': fix.accuracyMeters,
    'recordedAt': fix.recordedAt.toUtc().toIso8601String(),
    'mocked': fix.isMocked,
    if (fix.speedMetersPerSecond != null) 'speedMetersPerSecond': fix.speedMetersPerSecond!,
    if (fix.headingDegrees != null) 'headingDegrees': fix.headingDegrees!,
  };
}
