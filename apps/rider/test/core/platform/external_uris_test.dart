import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/platform/external_uris.dart';
import 'package:rider_app/core/platform/map_destination.dart';

void main() {
  const destination = MapDestination(latitude: 12.64, longitude: -8.0);

  test('iOS opens Apple Maps with driving directions', () {
    final uri = directionsUri(TargetPlatform.iOS, destination);

    expect(uri.host, 'maps.apple.com');
    expect(uri.queryParameters, {'daddr': '12.64,-8.0', 'dirflg': 'd'});
  });

  test('Android opens Google Maps directions', () {
    final uri = directionsUri(TargetPlatform.android, destination);

    expect(uri.host, 'www.google.com');
    expect(uri.path, '/maps/dir/');
    expect(uri.queryParameters, {'api': '1', 'destination': '12.64,-8.0'});
  });

  test('a phone number becomes a tel link', () {
    expect(phoneUri('+22370000001').toString(), 'tel:+22370000001');
  });
}
