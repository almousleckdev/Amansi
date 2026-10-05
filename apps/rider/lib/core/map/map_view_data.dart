import 'map_pin.dart';
import 'map_route_point.dart';

class MapViewData {
  const MapViewData({
    required this.centerLatitude,
    required this.centerLongitude,
    this.pins = const [],
    this.route = const [],
    this.showDriverLocation = true,
    this.interactive = true,
  });

  final double centerLatitude;
  final double centerLongitude;
  final List<MapPin> pins;
  final List<MapRoutePoint> route;
  final bool showDriverLocation;
  final bool interactive;
}
