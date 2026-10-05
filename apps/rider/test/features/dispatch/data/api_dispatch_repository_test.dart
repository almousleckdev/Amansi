import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/features/dispatch/data/api_dispatch_repository.dart';
import 'package:rider_app/features/dispatch/data/delivery_status.dart';
import 'package:rider_app/features/dispatch/data/history_outcome.dart';

import '../../../support/dispatch_json.dart';
import '../../../support/recording_http_adapter.dart';

void main() {
  late RecordingHttpAdapter adapter;
  late ApiDispatchRepository repository;

  setUp(() {
    adapter = RecordingHttpAdapter();
    repository = ApiDispatchRepository(adapter.client);
  });

  test('reads the presence', () async {
    adapter.nextResponse = presenceJson();

    final presence = await repository.presence();

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/driver/presence');
    expect(presence.isOnline, isTrue);
  });

  test('goes online with the position', () async {
    adapter.nextResponse = presenceJson();

    await repository.goOnline(latitude: 12.6, longitude: -8.1);

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/driver/presence/online');
    expect(adapter.body, {'latitude': 12.6, 'longitude': -8.1});
  });

  test('goes offline', () async {
    adapter.nextResponse = presenceJson(availability: 'OFFLINE', reachable: false, withPosition: false);

    final presence = await repository.goOffline();

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/driver/presence/offline');
    expect(presence.isOnline, isFalse);
  });

  test('reports the location with a put', () async {
    adapter.nextResponse = presenceJson();

    await repository.reportLocation(latitude: 12.7, longitude: -8.2);

    expect(adapter.method, 'PUT');
    expect(adapter.path, '/api/v1/driver/presence/location');
    expect(adapter.body, {'latitude': 12.7, 'longitude': -8.2});
  });

  test('reads the current offer', () async {
    adapter.nextResponse = offerJson();

    final offer = await repository.currentOffer();

    expect(adapter.path, '/api/v1/driver/offers/current');
    expect(offer!.orderReference, 'AMS-4587ABCD');
  });

  test('no content means no current offer or delivery', () async {
    adapter.statusCode = 204;
    adapter.nextResponse = null;

    expect(await repository.currentOffer(), isNull);
    expect(await repository.currentDelivery(), isNull);
  });

  test('accepts and declines an offer', () async {
    adapter.nextResponse = deliveryJson();
    final delivery = await repository.acceptOffer('offer-1');
    expect(adapter.path, '/api/v1/driver/offers/offer-1/accept');
    expect(delivery.status, DeliveryStatus.assigned);

    adapter.statusCode = 204;
    adapter.nextResponse = null;
    await repository.declineOffer('offer-1');
    expect(adapter.path, '/api/v1/driver/offers/offer-1/decline');
  });

  test('advances a delivery telling the server which step the driver is at', () async {
    adapter.nextResponse = deliveryJson(status: 'EN_ROUTE_TO_VENDOR');

    final delivery = await repository.advance('delivery-1', DeliveryStatus.assigned);

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/driver/deliveries/delivery-1/advance');
    expect(adapter.body, {'expectedStatus': 'ASSIGNED'});
    expect(delivery.status, DeliveryStatus.enRouteToVendor);
  });

  test('completes a delivery with the customer code', () async {
    adapter.nextResponse = deliveryJson(status: 'DELIVERED');

    await repository.complete('delivery-1', '4821');

    expect(adapter.path, '/api/v1/driver/deliveries/delivery-1/complete');
    expect(adapter.body, {'code': '4821'});
  });

  test('gives a delivery up with a reason', () async {
    adapter.statusCode = 204;
    adapter.nextResponse = null;

    await repository.release('delivery-1', 'Flat tyre');

    expect(adapter.path, '/api/v1/driver/deliveries/delivery-1/release');
    expect(adapter.body, {'reason': 'Flat tyre'});
  });

  test('reads a page of history for an outcome', () async {
    adapter.nextResponse = historyPageJson([historyEntryJson()], total: 25);

    final page = await repository.history(HistoryOutcome.delivered, page: 1, size: 10);

    expect(adapter.path, '/api/v1/driver/deliveries/history');
    expect(adapter.queryParameters, {'outcome': 'DELIVERED', 'page': 1, 'size': 10});
    expect(page.items.single.orderReference, 'AMS-4586EFGH');
  });

  test('reads the day summary', () async {
    adapter.nextResponse = daySummaryJson();

    final summary = await repository.daySummary();

    expect(adapter.path, '/api/v1/driver/summary/today');
    expect(summary.deliveries, 3);
  });

  test('turns a stale delivery step into a conflict carrying the server code', () async {
    adapter
      ..statusCode = 409
      ..nextResponse = {'detail': 'changed', 'code': 'DELIVERY_STATE_CONFLICT'};

    await expectLater(
      repository.advance('delivery-1', DeliveryStatus.assigned),
      throwsA(
        isA<ApiException>()
            .having((error) => error.kind, 'kind', ApiErrorKind.conflict)
            .having((error) => error.code, 'code', 'DELIVERY_STATE_CONFLICT'),
      ),
    );
  });
}
