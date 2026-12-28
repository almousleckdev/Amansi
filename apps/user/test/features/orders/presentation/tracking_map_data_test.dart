import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/data/geo_position_dto.dart';
import 'package:user_app/features/orders/data/tracking_dto.dart';
import 'package:user_app/features/orders/presentation/map/tracking_map_data.dart';

void main() {
  const customer = GeoPositionDto(latitude: 12.64, longitude: -8.0);
  const restaurant = GeoPositionDto(latitude: 12.65, longitude: -8.01);
  const rider = GeoPositionDto(latitude: 12.66, longitude: -8.02);
  const road = [
    GeoPositionDto(latitude: 12.66, longitude: -8.02),
    GeoPositionDto(latitude: 12.655, longitude: -8.015),
    GeoPositionDto(latitude: 12.65, longitude: -8.01),
  ];

  test('draws the road route when the server sent one', () {
    const data = TrackingMapData(customer: customer, restaurant: restaurant, rider: rider, roadRoute: road);

    expect(data.route, road);
  });

  test('falls back to a straight line from the rider to the restaurant before pickup', () {
    const data = TrackingMapData(customer: customer, restaurant: restaurant, rider: rider);

    expect(data.route, [rider, restaurant]);
  });

  test('falls back to a straight line from the rider to the customer after pickup', () {
    const data = TrackingMapData(customer: customer, restaurant: restaurant, rider: rider, riderHeadsToCustomer: true);

    expect(data.route, [rider, customer]);
  });

  test('draws nothing without a rider', () {
    const data = TrackingMapData(customer: customer, restaurant: restaurant);

    expect(data.route, isEmpty);
  });

  test('keeps the customer, the restaurant, the rider and the whole road in frame', () {
    const data = TrackingMapData(customer: customer, restaurant: restaurant, rider: rider, roadRoute: road);

    expect(data.points, hasLength(3 + road.length));
  });

  test('after pickup the map frames the rider and the customer, not the restaurant left behind', () {
    const data = TrackingMapData(customer: customer, restaurant: restaurant, rider: rider, riderHeadsToCustomer: true);

    expect(data.points, [customer, rider]);
  });

  test('reads the road route of the tracking response', () {
    final tracking = TrackingDto.fromJson({
      'id': 'delivery-1',
      'status': 'EN_ROUTE_TO_VENDOR',
      'route': [
        {'latitude': 12.66, 'longitude': -8.02},
        {'latitude': 12.65, 'longitude': -8.01},
      ],
    });

    expect(tracking.route.map((point) => point.latitude), [12.66, 12.65]);
  });

  test('a tracking response without a route has none', () {
    expect(TrackingDto.fromJson({'id': 'delivery-1', 'status': 'ASSIGNED'}).route, isEmpty);
  });

  test('understands a delivery cancelled by the customer', () {
    expect(TrackingDto.fromJson({'id': 'delivery-1', 'status': 'CANCELLED'}).status.hasBeenPickedUp, isFalse);
  });
}
