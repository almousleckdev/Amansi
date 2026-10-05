import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;

import '../../data/geo_position_dto.dart';
import 'tracking_map_data.dart';

class GoogleTrackingMap extends StatefulWidget {
  const GoogleTrackingMap({super.key, required this.data});

  final TrackingMapData data;

  @override
  State<GoogleTrackingMap> createState() => _GoogleTrackingMapState();
}

class _GoogleTrackingMapState extends State<GoogleTrackingMap> {
  static const _routeColor = Color(0xFF1B3B36);
  static const _routeWidth = 5;
  static const _boundsPadding = 90.0;
  static const _singlePointZoom = 15.0;

  maps.GoogleMapController? _controller;

  maps.LatLng _latLng(GeoPositionDto position) => maps.LatLng(position.latitude, position.longitude);

  maps.Marker _marker(String id, GeoPositionDto position, double hue) => maps.Marker(
    markerId: maps.MarkerId(id),
    position: _latLng(position),
    icon: maps.BitmapDescriptor.defaultMarkerWithHue(hue),
  );

  Future<void> _fit() async {
    final controller = _controller;
    if (controller == null) return;
    final points = widget.data.points.map(_latLng).toList();
    if (points.length == 1) {
      await controller.animateCamera(maps.CameraUpdate.newLatLngZoom(points.first, _singlePointZoom));
      return;
    }
    final south = points.map((point) => point.latitude).reduce((a, b) => a < b ? a : b);
    final north = points.map((point) => point.latitude).reduce((a, b) => a > b ? a : b);
    final west = points.map((point) => point.longitude).reduce((a, b) => a < b ? a : b);
    final east = points.map((point) => point.longitude).reduce((a, b) => a > b ? a : b);
    final bounds = maps.LatLngBounds(southwest: maps.LatLng(south, west), northeast: maps.LatLng(north, east));
    await controller.animateCamera(maps.CameraUpdate.newLatLngBounds(bounds, _boundsPadding));
  }

  @override
  void didUpdateWidget(GoogleTrackingMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed =
        oldWidget.data.rider?.latitude != widget.data.rider?.latitude ||
        oldWidget.data.rider?.longitude != widget.data.rider?.longitude;
    if (changed) _fit();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final route = data.route;
    return maps.GoogleMap(
      initialCameraPosition: maps.CameraPosition(target: _latLng(data.customer), zoom: _singlePointZoom),
      onMapCreated: (controller) {
        _controller = controller;
        _fit();
      },
      padding: EdgeInsets.only(bottom: data.bottomInset),
      markers: {
        _marker('customer', data.customer, maps.BitmapDescriptor.hueGreen),
        if (data.restaurant != null) _marker('restaurant', data.restaurant!, maps.BitmapDescriptor.hueOrange),
        if (data.rider != null) _marker('rider', data.rider!, maps.BitmapDescriptor.hueAzure),
      },
      polylines: {
        if (route.length > 1)
          maps.Polyline(
            polylineId: const maps.PolylineId('route'),
            color: _routeColor,
            width: _routeWidth,
            points: route.map(_latLng).toList(),
          ),
      },
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
      myLocationButtonEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
    );
  }
}
