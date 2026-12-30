import 'package:amansi_network/testing.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/rider_tracking/data/api_order_rider_repository.dart';

void main() {
  late RecordingHttpAdapter server;

  setUp(() => server = RecordingHttpAdapter());

  test('reads the rider of an order', () async {
    server.nextResponse = {
      'deliveryId': 'd-1',
      'status': 'ASSIGNED',
      'driverFirstName': 'Moussa',
      'restaurant': {'name': 'Chez Awa', 'latitude': 12.63, 'longitude': -8.0},
      'riderPosition': null,
    };

    final rider = await ApiOrderRiderRepository(server.client).find('o-1');

    expect(server.path, '/api/v1/vendor/delivery-tracking/orders/o-1');
    expect(rider!.status, DeliveryStatus.assigned);
    expect(rider.firstName, 'Moussa');
    expect(rider.position, isNull);
  });

  test('an order nobody delivers yet has no rider', () async {
    server
      ..statusCode = 404
      ..nextResponse = {'detail': 'delivery not found'};

    expect(await ApiOrderRiderRepository(server.client).find('o-1'), isNull);
  });
}
