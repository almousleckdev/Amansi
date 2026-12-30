import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/platform/external_uris.dart';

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
}
