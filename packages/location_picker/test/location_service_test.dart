import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('LatLng exposes the coordinates it was built with', () {
    const point = LatLng(latitude: 12.6392, longitude: -8.0029);

    expect(point.latitude, 12.6392);
    expect(point.longitude, -8.0029);
  });
}
