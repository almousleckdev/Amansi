import 'package:amansi_order_progress/amansi_order_progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/order_progress/order_progress_api.dart';

import '../../support/recording_http_adapter.dart';

void main() {
  const root = '/api/v1/customer/order-progress';
  late RecordingHttpAdapter server;
  late OrderProgressApi api;

  setUp(() {
    server = RecordingHttpAdapter();
    api = OrderProgressApi(server.client);
  });

  test('reads the card of an order in the asked language', () async {
    server.nextResponse = {
      'orderId': 'order-1',
      'stage': 'RIDER_COMING',
      'percent': 74,
      'headline': 'Votre commande arrive',
      'detail': 'Arrivée estimée 12:42 – 12:47',
      'updatedAt': 1000,
    };

    final card = await api.card('order-1', language: 'fr');

    expect((server.method, server.path), ('GET', '$root/order-1'));
    expect(server.queryParameters, {'language': 'fr'});
    expect((card.stage, card.percent, card.detail), ('RIDER_COMING', 74, 'Arrivée estimée 12:42 – 12:47'));
  });

  test('registers the phone and an order on their own addresses', () async {
    await api.register(const OrderProgressToken(value: 'aa'), environment: 'SANDBOX');
    await api.register(
      const OrderProgressToken(value: 'bb', orderId: 'order-1'),
      environment: 'SANDBOX',
    );

    expect(server.requests.map((request) => request.path), ['$root/iphone', '$root/order-1/iphone']);
    expect(server.body, {'token': 'bb', 'environment': 'SANDBOX'});
  });
}
