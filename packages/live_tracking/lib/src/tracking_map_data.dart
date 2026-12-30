import 'geo_position_dto.dart';

class TrackingMapData {
  const TrackingMapData({
    this.customer,
    this.restaurant,
    this.rider,
    this.roadRoute = const [],
    this.riderHeadsToCustomer = false,
    this.bottomInset = 0,
  });

  final GeoPositionDto? customer;
  final GeoPositionDto? restaurant;
  final GeoPositionDto? rider;
  final List<GeoPositionDto> roadRoute;
  final bool riderHeadsToCustomer;
  final double bottomInset;

  GeoPositionDto? get destination => riderHeadsToCustomer ? customer : restaurant;

  List<GeoPositionDto> get points => [?customer, ?_restaurantInView, ?rider, ...roadRoute];

  GeoPositionDto? get _restaurantInView =>
      riderHeadsToCustomer && rider != null && customer != null ? null : restaurant;

  List<GeoPositionDto> get route {
    if (roadRoute.length > 1) return roadRoute;
    final from = rider;
    final to = destination;
    return from == null || to == null ? const [] : [from, to];
  }
}
