import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/map/map_pin_kind.dart';
import 'package:rider_app/core/map/map_route_point.dart';
import 'package:rider_app/features/dispatch/data/delivery_dto.dart';
import 'package:rider_app/features/dispatch/presentation/widgets/delivery_map_data_factory.dart';

import '../../../support/dispatch_json.dart';

void main() {
  const driver = MapRoutePoint(latitude: 12.64, longitude: -8.0);

  DeliveryDto delivery({String status = 'ASSIGNED', List<Map<String, double>> route = const []}) =>
      DeliveryDto.fromJson({...deliveryJson(status: status), 'route': route});

  test('draws the road route the server sent', () {
    final data = DeliveryMapDataFactory.build(
      delivery: delivery(
        route: [
          {'latitude': 12.64, 'longitude': -8.0},
          {'latitude': 12.641, 'longitude': -8.002},
          {'latitude': 12.642, 'longitude': -8.004},
        ],
      ),
      driver: driver,
    );

    expect(data.route, hasLength(3));
    expect(data.route[1].longitude, -8.002);
  });

  test('falls back to a straight line from the driver to the next stop when there is no road route', () {
    final data = DeliveryMapDataFactory.build(delivery: delivery(), driver: driver);

    expect(data.route, hasLength(2));
    expect(data.route.first.latitude, driver.latitude);
  });

  test('shows the driver, the restaurant and the customer', () {
    final data = DeliveryMapDataFactory.build(delivery: delivery(), driver: driver, bottomInset: 200);

    expect(data.driver, isNotNull);
    expect(data.pins.map((pin) => pin.kind), [MapPinKind.restaurant, MapPinKind.customer]);
    expect(data.bottomInset, 200);
  });

  test('without a driver position the map is centred on the next stop and nothing is drawn for the driver', () {
    final data = DeliveryMapDataFactory.build(delivery: delivery(), driver: null);

    expect(data.driver, isNull);
    expect(data.route, hasLength(1));
  });

  test('every point of the route, the driver and the pins is kept in frame', () {
    final data = DeliveryMapDataFactory.build(delivery: delivery(), driver: driver);

    expect(data.framedPoints.length, data.route.length + 1 + data.pins.length);
  });

  test('a delivery cancelled by the customer is understood', () {
    expect(delivery(status: 'CANCELLED').status.hasBeenPickedUp, isFalse);
  });
}
