import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;

import 'map_pin_kind.dart';
import 'map_view_data.dart';

class GoogleDriverMap extends StatelessWidget {
  const GoogleDriverMap({super.key, required this.data});

  static const _zoom = 14.5;
  static const _routeColor = Color(0xFF1E4F8A);
  static const _routeWidth = 5;

  final MapViewData data;

  @override
  Widget build(BuildContext context) {
    return maps.GoogleMap(
      initialCameraPosition: maps.CameraPosition(
        target: maps.LatLng(data.centerLatitude, data.centerLongitude),
        zoom: _zoom,
      ),
      markers: {
        for (final (index, pin) in data.pins.indexed)
          maps.Marker(
            markerId: maps.MarkerId('pin-$index'),
            position: maps.LatLng(pin.latitude, pin.longitude),
            icon: maps.BitmapDescriptor.defaultMarkerWithHue(
              pin.kind == MapPinKind.restaurant ? maps.BitmapDescriptor.hueOrange : maps.BitmapDescriptor.hueGreen,
            ),
          ),
      },
      polylines: {
        if (data.route.length > 1)
          maps.Polyline(
            polylineId: const maps.PolylineId('route'),
            color: _routeColor,
            width: _routeWidth,
            points: [for (final point in data.route) maps.LatLng(point.latitude, point.longitude)],
          ),
      },
      myLocationEnabled: data.showDriverLocation,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
      scrollGesturesEnabled: data.interactive,
      zoomGesturesEnabled: data.interactive,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
    );
  }
}
