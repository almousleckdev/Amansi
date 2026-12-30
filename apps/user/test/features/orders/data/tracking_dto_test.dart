import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/data/tracking_dto.dart';

void main() {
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
