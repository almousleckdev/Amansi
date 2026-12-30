import 'package:amansi_network/testing.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/deliveries/data/api_delivery_repository.dart';

void main() {
  test('reads a page of deliveries, with or without a rider', () async {
    final server = RecordingHttpAdapter();
    Map<String, dynamic> delivery(String status, String? rider) => {
      'deliveryId': 'd-1',
      'orderId': 'o-1',
      'orderReference': 'AMS-7K2Q4F2A',
      'status': status,
      'driverFirstName': rider,
      'dropoffLandmark': 'Près de la mosquée',
      'dropoffNeighborhood': null,
      'itemCount': 2,
      'distanceMeters': 2440,
      'createdAt': '2026-12-29T12:00:00Z',
      'deliveredAt': null,
    };
    server.nextResponse = {
      'items': [delivery('DELIVERED', 'Moussa'), delivery('UNASSIGNED', null)],
      'page': 1,
      'size': 20,
      'total': 41,
    };

    final page = await ApiDeliveryRepository(server.client).list(page: 1, size: 20);

    expect(server.path, startsWith('/api/v1/vendor/deliveries'));
    expect(page.hasMore, isTrue);
    expect(page.items.map((delivery) => delivery.status), [DeliveryStatus.delivered, DeliveryStatus.unassigned]);
    expect(page.items.map((delivery) => delivery.riderFirstName), ['Moussa', null]);
    expect(page.items.first.destination, 'Près de la mosquée');
    expect(page.items.first.createdAt, DateTime.utc(2026, 12, 29, 12));
  });
}
