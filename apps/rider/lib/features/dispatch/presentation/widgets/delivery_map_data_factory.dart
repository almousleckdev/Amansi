import '../../../../core/map/map_pin.dart';
import '../../../../core/map/map_pin_kind.dart';
import '../../../../core/map/map_route_point.dart';
import '../../../../core/map/map_view_data.dart';
import '../../data/delivery_dto.dart';

class DeliveryMapDataFactory {
  const DeliveryMapDataFactory._();

  static MapViewData build({
    required DeliveryDto delivery,
    required MapRoutePoint? driver,
    double bottomInset = 0,
    bool interactive = true,
  }) {
    final pickup = delivery.pickup;
    final dropoff = delivery.dropoff;
    final headsToCustomer = delivery.status.hasBeenPickedUp;
    final target = headsToCustomer
        ? MapRoutePoint(latitude: dropoff.latitude, longitude: dropoff.longitude)
        : MapRoutePoint(latitude: pickup.latitude, longitude: pickup.longitude);
    final route = delivery.route.isNotEmpty
        ? [for (final point in delivery.route) MapRoutePoint(latitude: point.latitude, longitude: point.longitude)]
        : [?driver, target];
    return MapViewData(
      centerLatitude: driver?.latitude ?? target.latitude,
      centerLongitude: driver?.longitude ?? target.longitude,
      pins: [
        MapPin(kind: MapPinKind.restaurant, latitude: pickup.latitude, longitude: pickup.longitude),
        MapPin(kind: MapPinKind.customer, latitude: dropoff.latitude, longitude: dropoff.longitude),
      ],
      route: route,
      routeFollowsRoads: delivery.route.isNotEmpty,
      destination: target,
      driver: driver,
      bottomInset: bottomInset,
      interactive: interactive,
    );
  }
}
