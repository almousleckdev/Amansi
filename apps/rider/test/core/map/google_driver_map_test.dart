import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:rider_app/core/map/google_driver_map.dart';
import 'package:rider_app/core/map/map_route_point.dart';
import 'package:rider_app/core/map/map_view_data.dart';

import '../../support/recording_maps_platform.dart';

void main() {
  testWidgets('draws the rider where the rider is as soon as the position is known', (tester) async {
    final platform = RecordingMapsPlatform();
    GoogleMapsFlutterPlatform.instance = platform;
    Widget map(MapRoutePoint? driver) => MaterialApp(
      home: GoogleDriverMap(data: MapViewData(centerLatitude: 12.6, centerLongitude: -8, driver: driver)),
    );

    await tester.pumpWidget(map(null));
    platform.onCreated!(0);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pumpWidget(map(const MapRoutePoint(latitude: 12.61, longitude: -8.01)));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump(const Duration(seconds: 2));

    final rider = platform.markers[const MarkerId('driver')];
    expect(rider?.position, const LatLng(12.61, -8.01));
    expect(rider?.icon, isA<BytesMapBitmap>());
  });
}
