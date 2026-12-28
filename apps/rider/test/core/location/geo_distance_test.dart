import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/location/geo_distance.dart';

import '../../support/fake_location_service.dart';

void main() {
  test('the same point is zero metres away', () {
    expect(GeoDistance.metersBetween(fixAt(12.64, -8.0), fixAt(12.64, -8.0)), 0);
  });

  test('a thousandth of a degree of latitude is about 111 metres', () {
    expect(GeoDistance.metersBetween(fixAt(12.640, -8.0), fixAt(12.641, -8.0)), closeTo(111.2, 0.5));
  });

  test('the distance is the same in both directions', () {
    final a = fixAt(12.64, -8.0);
    final b = fixAt(12.65, -8.02);
    expect(GeoDistance.metersBetween(a, b), GeoDistance.metersBetween(b, a));
  });
}
