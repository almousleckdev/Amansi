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
  static const _markerAsset = 'assets/icons/rider_marker.png';
  static const _riderGlide = Duration(milliseconds: 4200);

  late final RoadPositionController _rider = RoadPositionController(vsync: this, glideDuration: _riderGlide)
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
    _syncRider();
    _loadRiderIcon();
  }

  Future<void> _loadRiderIcon() async {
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

  void _onGlide() => setState(() => _facesLeft = MovingRiderMarker.facesLeft(_rider.bearing, before: _facesLeft));

  static MapPoint? _pointOf(GeoPositionDto? position) =>
      position == null ? null : MapPoint(position.latitude, position.longitude);

  void _syncRoad() => _rider.setRoad([
    for (final point in widget.data.roadRoute) MapPoint(point.latitude, point.longitude),
  ], destination: _pointOf(widget.data.destination));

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
    final target = widget.data.destination;
    final moves = _camera.shouldMove(
      rider: _pointOf(rider),
      target: _pointOf(target),
      pinCount: widget.data.restaurant == null ? 1 : 2,
      bottomInset: widget.data.bottomInset,
    );
    if (!moves) return;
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
    _syncRoad();
    _syncRider();
    _fit();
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
    final roadAhead = _rider.roadAhead;
    final route = roadAhead.isEmpty
        ? data.route.map(_latLng).toList()
        : [for (final point in roadAhead) maps.LatLng(point.latitude, point.longitude)];
    final rider = _rider.position;
    final bearing = _rider.bearing;
    final pointer = _pointer;
    final riderIcon = _facesLeft ? _facingLeft : _facingRight;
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
        if (rider != null && bearing != null && pointer != null)
          maps.Marker(
            markerId: const maps.MarkerId('rider-heading'),
            position: maps.LatLng(rider.latitude, rider.longitude),
            icon: pointer,
            anchor: const Offset(0.5, 0.5),
            rotation: bearing,
            flat: true,
            zIndexInt: 1,
          ),
        if (rider != null)
          maps.Marker(
            markerId: const maps.MarkerId('rider'),
            position: maps.LatLng(rider.latitude, rider.longitude),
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
            points: route,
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
