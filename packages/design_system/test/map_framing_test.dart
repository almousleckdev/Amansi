import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('measures the distance between two points in metres', () {
    final meters = MapFraming.metersBetween(12.6347, -8.0169, 12.5969, -8.0221);

    expect(meters, closeTo(4300, 100));
  });

  test('the same point is zero metres away', () {
    expect(MapFraming.metersBetween(12.6, -8.0, 12.6, -8.0), 0);
  });

  test('follows the rider while the next stop is far away', () {
    expect(
      MapFraming.followsRider(riderLatitude: 12.6434, riderLongitude: -8.0277, targetLatitude: 12.5969, targetLongitude: -8.0221),
      isTrue,
    );
  });

  test('frames the rider and the next stop together once they are close', () {
    expect(
      MapFraming.followsRider(riderLatitude: 12.6000, riderLongitude: -8.0230, targetLatitude: 12.5969, targetLongitude: -8.0221),
      isFalse,
    );
  });
}
