import '../../data/geo_position_dto.dart';

class TrackingMapData {
  const TrackingMapData({
    required this.customer,
    this.restaurant,
    this.rider,
    this.riderHeadsToCustomer = false,
    this.bottomInset = 0,
  });

  final GeoPositionDto customer;
  final GeoPositionDto? restaurant;
  final GeoPositionDto? rider;
  final bool riderHeadsToCustomer;
  final double bottomInset;

  List<GeoPositionDto> get points => [customer, ?restaurant, ?rider];

  List<GeoPositionDto> get route {
    final from = rider;
    final to = riderHeadsToCustomer ? customer : restaurant;
    return from == null || to == null ? const [] : [from, to];
  }
}
