import 'map_pin.dart';
import 'map_route_point.dart';

class MapViewData {
  const MapViewData({
    required this.centerLatitude,
    required this.centerLongitude,
    this.pins = const [],
    this.route = const [],
    this.routeFollowsRoads = false,
    this.destination,
    this.driver,
    this.bottomInset = 0,
    this.showDriverLocation = true,
    this.interactive = true,
  });

  final double centerLatitude;
  final double centerLongitude;
  final List<MapPin> pins;
  final List<MapRoutePoint> route;
  final bool routeFollowsRoads;
  final MapRoutePoint? destination;
  final MapRoutePoint? driver;
  final double bottomInset;
  final bool showDriverLocation;
  final bool interactive;

  List<MapRoutePoint> get framedPoints => [
    ...route,
    ?driver,
    for (final pin in pins) MapRoutePoint(latitude: pin.latitude, longitude: pin.longitude),
  ];
}
