import 'geo_position.dart';

class LocationFixFilter {
  const LocationFixFilter._();

  static const maxAccuracyMeters = 50.0;
  static const maxRelaxedAccuracyMeters = 100.0;

  static bool accepts(GeoPosition fix, {required bool relaxed}) {
    final limit = relaxed ? maxRelaxedAccuracyMeters : maxAccuracyMeters;
    return fix.accuracyMeters > 0 && fix.accuracyMeters <= limit;
  }
}
