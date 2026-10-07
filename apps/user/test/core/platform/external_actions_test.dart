import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/platform/external_actions.dart';
import 'package:user_app/core/platform/map_destination.dart';

void main() {
  const destination = MapDestination(latitude: 12.6392, longitude: -8.0029);

  test('opens Apple Maps with driving directions on iOS', () {
    final uri = directionsUri(TargetPlatform.iOS, destination);

    expect(uri.host, 'maps.apple.com');
    expect(uri.queryParameters['daddr'], '12.6392,-8.0029');
    expect(uri.queryParameters['dirflg'], 'd');
  });

  test('opens Google Maps directions on Android', () {
    final uri = directionsUri(TargetPlatform.android, destination);

    expect(uri.host, 'www.google.com');
    expect(uri.path, '/maps/dir/');
    expect(uri.queryParameters['api'], '1');
    expect(uri.queryParameters['destination'], '12.6392,-8.0029');
  });

  test('links to the place on the map for sharing', () {
    final uri = placeUri(destination);

    expect(uri.toString(), 'https://www.google.com/maps/search/?api=1&query=12.6392%2C-8.0029');
  });

  test('dials a phone number', () {
    expect(phoneUri('+22370000000').toString(), 'tel:+22370000000');
  });
}
