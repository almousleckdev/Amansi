import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;

import 'map_pin_kind.dart';
import 'map_route_point.dart';
import 'map_view_data.dart';

class GoogleDriverMap extends StatefulWidget {
  const GoogleDriverMap({super.key, required this.data});

  final MapViewData data;

  @override
  State<GoogleDriverMap> createState() => _GoogleDriverMapState();
}

class _GoogleDriverMapState extends State<GoogleDriverMap> with SingleTickerProviderStateMixin {
  static const _zoom = 14.5;
  static const _routeColor = Color(0xFF1E4F8A);
  static const _routeWidth = 6;
  static const _boundsPadding = 70.0;
  static const _driverGlide = Duration(milliseconds: 1400);
  static const _markerAsset = 'assets/icons/rider_marker.png';

  late final RoadPositionController _driver = RoadPositionController(vsync: this, glideDuration: _driverGlide)
    ..addListener(_onGlide);
  final RiderCamera _camera = RiderCamera();
  bool _facesLeft = false;
  maps.GoogleMapController? _controller;
  maps.BitmapDescriptor? _facingRight;
  maps.BitmapDescriptor? _facingLeft;
  maps.BitmapDescriptor? _pointer;

  @override
  void initState() {
    super.initState();
    _syncRoad();
    _syncDriver();
    _loadDriverIcon();
  }

  Future<void> _loadDriverIcon() async {
    final marker = await MovingRiderMarker.render(await rootBundle.load(_markerAsset));
    if (!mounted) return;
    setState(() {
      _facingRight = _icon(marker.facingRight, MovingRiderMarker.riderSize);
      _facingLeft = _icon(marker.facingLeft, MovingRiderMarker.riderSize);
      _pointer = _icon(marker.pointer, MovingRiderMarker.pointerSize);
    });
  }

  static maps.BitmapDescriptor _icon(Uint8List png, double size) =>
      maps.BitmapDescriptor.bytes(png, width: size, height: size, imagePixelRatio: MovingRiderMarker.pixelRatio);

  void _onGlide() => setState(() => _facesLeft = MovingRiderMarker.facesLeft(_driver.bearing, before: _facesLeft));

  static MapPoint? _pointOf(MapRoutePoint? point) => point == null ? null : MapPoint(point.latitude, point.longitude);

  void _syncRoad() => _driver.setRoad([
    if (widget.data.routeFollowsRoads)
      for (final point in widget.data.route) MapPoint(point.latitude, point.longitude),
  ], destination: _pointOf(widget.data.destination));

  void _syncDriver() {
    final driver = widget.data.driver;
    if (driver == null) {
      _driver.clear();
      return;
    }
    _driver.moveTo(driver.latitude, driver.longitude);
  }

  maps.LatLng _latLng(MapRoutePoint point) => maps.LatLng(point.latitude, point.longitude);

  Future<void> _frame() async {
    final controller = _controller;
    if (controller == null) return;
    final driver = widget.data.driver;
    final target = widget.data.destination;
    final moves = _camera.shouldMove(
      rider: _pointOf(driver),
      target: _pointOf(target),
      pinCount: widget.data.pins.length,
      bottomInset: widget.data.bottomInset,
    );
    if (!moves) return;
    if (driver != null &&
        target != null &&
        MapFraming.followsRider(
          riderLatitude: driver.latitude,
          riderLongitude: driver.longitude,
          targetLatitude: target.latitude,
          targetLongitude: target.longitude,
        )) {
      await controller.animateCamera(maps.CameraUpdate.newLatLngZoom(_latLng(driver), MapFraming.followZoom));
      return;
    }
    final points = widget.data.framedPoints;
    if (points.isEmpty) return;
    if (points.length == 1) {
      await controller.animateCamera(maps.CameraUpdate.newLatLngZoom(_latLng(points.first), _zoom));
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
  void didUpdateWidget(GoogleDriverMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncRoad();
    _syncDriver();
    _frame();
  }

  @override
  void dispose() {
    _driver
      ..removeListener(_onGlide)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final driver = _driver.position;
    final bearing = _driver.bearing;
    final pointer = _pointer;
    final driverIcon = _facesLeft ? _facingLeft : _facingRight;
    final roadAhead = _driver.roadAhead.isEmpty
        ? [for (final point in data.route) ?_pointOf(point)]
        : _driver.roadAhead;
    return maps.GoogleMap(
      initialCameraPosition: maps.CameraPosition(
        target: maps.LatLng(data.centerLatitude, data.centerLongitude),
        zoom: _zoom,
      ),
      onMapCreated: (controller) {
        _controller = controller;
        _frame();
      },
      padding: EdgeInsets.only(bottom: data.bottomInset),
      markers: {
        for (final (index, pin) in data.pins.indexed)
          maps.Marker(
            markerId: maps.MarkerId('pin-$index'),
            position: maps.LatLng(pin.latitude, pin.longitude),
            icon: maps.BitmapDescriptor.defaultMarkerWithHue(
              pin.kind == MapPinKind.restaurant ? maps.BitmapDescriptor.hueOrange : maps.BitmapDescriptor.hueGreen,
            ),
          ),
        if (driver != null && bearing != null && pointer != null)
          maps.Marker(
            markerId: const maps.MarkerId('driver-heading'),
            position: maps.LatLng(driver.latitude, driver.longitude),
            icon: pointer,
            anchor: const Offset(0.5, 0.5),
            rotation: bearing,
            flat: true,
            zIndexInt: 1,
          ),
        if (driver != null && driverIcon != null)
          maps.Marker(
            markerId: const maps.MarkerId('driver'),
            position: maps.LatLng(driver.latitude, driver.longitude),
            icon: driverIcon,
            anchor: const Offset(0.5, 0.5),
            zIndexInt: 2,
          ),
      },
      polylines: {
        if (roadAhead.length > 1)
          maps.Polyline(
            polylineId: const maps.PolylineId('route'),
            color: _routeColor,
            width: _routeWidth,
            jointType: maps.JointType.round,
            startCap: maps.Cap.roundCap,
            endCap: maps.Cap.roundCap,
            points: [for (final point in roadAhead) maps.LatLng(point.latitude, point.longitude)],
          ),
      },
      myLocationEnabled: data.showDriverLocation && driverIcon == null,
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
