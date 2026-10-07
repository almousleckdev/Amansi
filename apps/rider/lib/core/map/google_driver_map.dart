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
  static const _markerAsset = 'assets/icons/delivery.jpeg';
  static const _markerSize = 120.0;
  static const _markerCrop = 0.66;
  static const _markerLogicalWidth = 52.0;

  late final SmoothPositionController _driver = SmoothPositionController(vsync: this)..addListener(_onGlide);
  maps.GoogleMapController? _controller;
  maps.BitmapDescriptor? _driverIcon;

  @override
  void initState() {
    super.initState();
    _syncDriver();
    _loadDriverIcon();
  }

  Future<void> _loadDriverIcon() async {
    final source = await rootBundle.load(_markerAsset);
    final png = await CircularMarkerImage.render(
      source,
      size: _markerSize,
      borderColor: AmansiColors.primary,
      cropFraction: _markerCrop,
    );
    if (!mounted) return;
    setState(() {
      _driverIcon = maps.BitmapDescriptor.bytes(
        png,
        width: _markerLogicalWidth,
        height: _markerLogicalWidth,
        imagePixelRatio: _markerSize / _markerLogicalWidth,
      );
    });
  }

  void _onGlide() => setState(() {});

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
    final target = widget.data.route.isEmpty ? null : widget.data.route.last;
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
    final before = oldWidget.data;
    final after = widget.data;
    _syncDriver();
    final moved =
        before.driver?.latitude != after.driver?.latitude ||
        before.driver?.longitude != after.driver?.longitude ||
        before.route.length != after.route.length ||
        before.bottomInset != after.bottomInset ||
        before.pins.length != after.pins.length ||
        _targetOf(before) != _targetOf(after);
    if (moved) _frame();
  }

  (double, double)? _targetOf(MapViewData data) => data.route.isEmpty
      ? null
      : (data.route.last.latitude, data.route.last.longitude);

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
    final driverIcon = _driverIcon;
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
        if (_driver.hasPosition && driverIcon != null)
          maps.Marker(
            markerId: const maps.MarkerId('driver'),
            position: maps.LatLng(_driver.latitude, _driver.longitude),
            icon: driverIcon,
            anchor: const Offset(0.5, 0.5),
            zIndexInt: 2,
          ),
      },
      polylines: {
        if (data.route.length > 1)
          maps.Polyline(
            polylineId: const maps.PolylineId('route'),
            color: _routeColor,
            width: _routeWidth,
            jointType: maps.JointType.round,
            startCap: maps.Cap.roundCap,
            endCap: maps.Cap.roundCap,
            points: [for (final point in data.route) _latLng(point)],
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
