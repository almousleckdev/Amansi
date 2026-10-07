import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/data/delivery_status.dart';
import 'package:user_app/features/orders/data/delivery_tracking_repository.dart';

import '../../../support/recording_http_adapter.dart';

void main() {
  late RecordingHttpAdapter adapter;
  late DeliveryTrackingRepository repository;

  setUp(() {
    adapter = RecordingHttpAdapter();
    repository = DeliveryTrackingRepository(adapter.client);
  });

  test('reads the rider, the code, the remaining leg and the arrival window', () async {
    adapter.nextResponse = {
      'id': 'd-1',
      'status': 'EN_ROUTE_TO_VENDOR',
      'deliveryCode': '4821',
      'driver': {
        'id': 'dr-1',
        'name': 'Moussa',
        'phoneNumber': '+22370000042',
        'vehicleType': 'MOTORCYCLE',
        'plateNumber': 'AB-1',
      },
      'driverPosition': {'latitude': 12.6, 'longitude': -8.0, 'reportedAt': '2026-10-05T12:00:00Z'},
      'remaining': {'distanceMeters': 1400, 'minutes': 6},
      'arrival': {'earliest': '2026-10-05T12:29:00Z', 'latest': '2026-10-05T12:44:00Z'},
    };

    final tracking = (await repository.fetch('order-1'))!;

    expect(adapter.path, '/api/v1/customer/orders/order-1/delivery');
    expect(tracking.status, DeliveryStatus.enRouteToVendor);
    expect(tracking.deliveryCode, '4821');
    expect(tracking.driver!.name, 'Moussa');
    expect(tracking.driverPosition!.latitude, 12.6);
    expect(tracking.remaining!.minutes, 6);
    expect(tracking.arrival!.latest, DateTime.utc(2026, 10, 5, 12, 44));
  });

  test('a delivery that does not exist yet is not an error', () async {
    adapter.statusCode = 404;
    adapter.nextResponse = {'detail': 'delivery not found'};

    expect(await repository.fetch('order-1'), isNull);
  });
}
