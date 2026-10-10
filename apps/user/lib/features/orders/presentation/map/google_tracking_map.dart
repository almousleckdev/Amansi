import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;

import '../../data/geo_position_dto.dart';
import 'tracking_map_data.dart';

class GoogleTrackingMap extends StatefulWidget {
  const GoogleTrackingMap({super.key, required this.data});

  final TrackingMapData data;

  @override
  State<GoogleTrackingMap> createState() => _GoogleTrackingMapState();
}

class _GoogleTrackingMapState extends State<GoogleTrackingMap> with SingleTickerProviderStateMixin {
  static const _routeColor = Color(0xFF1B3B36);
  static const _routeWidth = 6;
  static const _boundsPadding = 90.0;
  static const _singlePointZoom = 15.0;
  static const _markerAsset = 'assets/icons/delivery.jpeg';
  static const _markerSize = 120.0;
  static const _markerCrop = 0.66;
  static const _markerLogicalWidth = 52.0;
  static const _riderGlide = Duration(milliseconds: 4200);

  late final SmoothPositionController _rider = SmoothPositionController(vsync: this, glideDuration: _riderGlide)
    ..addListener(_onGlide);
  maps.GoogleMapController? _controller;
  maps.BitmapDescriptor? _riderIcon;

  @override
  void initState() {
    super.initState();
    _syncRider();
    _loadRiderIcon();
  }

  Future<void> _loadRiderIcon() async {
    final source = await rootBundle.load(_markerAsset);
    final png = await CircularMarkerImage.render(
      source,
      size: _markerSize,
      borderColor: AmansiColors.primary,
      cropFraction: _markerCrop,
    );
    if (!mounted) return;
    setState(() {
      _riderIcon = maps.BitmapDescriptor.bytes(
        png,
        width: _markerLogicalWidth,
        height: _markerLogicalWidth,
        imagePixelRatio: _markerSize / _markerLogicalWidth,
      );
    });
  }

  void _onGlide() => setState(() {});

  void _syncRider() {
    final rider = widget.data.rider;
    if (rider == null) {
      _rider.clear();
      return;
    }
    _rider.moveTo(rider.latitude, rider.longitude);
  }

  maps.LatLng _latLng(GeoPositionDto position) => maps.LatLng(position.latitude, position.longitude);

  maps.Marker _marker(String id, GeoPositionDto position, double hue) => maps.Marker(
    markerId: maps.MarkerId(id),
    position: _latLng(position),
    icon: maps.BitmapDescriptor.defaultMarkerWithHue(hue),
  );

  Future<void> _fit() async {
    final controller = _controller;
    if (controller == null) return;
    final rider = widget.data.rider;
    final target = widget.data.riderHeadsToCustomer ? widget.data.customer : widget.data.restaurant;
    if (rider != null &&
        target != null &&
        MapFraming.followsRider(
          riderLatitude: rider.latitude,
          riderLongitude: rider.longitude,
          targetLatitude: target.latitude,
          targetLongitude: target.longitude,
        )) {
      await controller.animateCamera(maps.CameraUpdate.newLatLngZoom(_latLng(rider), MapFraming.followZoom));
      return;
    }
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
    _syncRider();
    final before = oldWidget.data;
    final after = widget.data;
    final changed =
        before.rider?.latitude != after.rider?.latitude ||
        before.rider?.longitude != after.rider?.longitude ||
        before.roadRoute.length != after.roadRoute.length ||
        before.bottomInset != after.bottomInset;
    if (changed) _fit();
  }

  @override
  void dispose() {
    _rider
      ..removeListener(_onGlide)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final route = data.route;
    final riderIcon = _riderIcon;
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
        if (_rider.hasPosition)
          maps.Marker(
            markerId: const maps.MarkerId('rider'),
            position: maps.LatLng(_rider.latitude, _rider.longitude),
            icon: riderIcon ?? maps.BitmapDescriptor.defaultMarkerWithHue(maps.BitmapDescriptor.hueAzure),
            anchor: const Offset(0.5, 0.5),
            zIndexInt: 2,
          ),
      },
      polylines: {
        if (route.length > 1)
          maps.Polyline(
            polylineId: const maps.PolylineId('route'),
            color: _routeColor,
            width: _routeWidth,
            jointType: maps.JointType.round,
            startCap: maps.Cap.roundCap,
            endCap: maps.Cap.roundCap,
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
