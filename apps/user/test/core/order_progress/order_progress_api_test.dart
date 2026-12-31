import 'package:amansi_network/testing.dart';
import 'package:amansi_order_progress/amansi_order_progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/order_progress/order_progress_api.dart';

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

    final card = await api.card((subject: ProgressSubject.order, id: 'order-1'), language: 'fr');

    expect((server.method, server.path), ('GET', '$root/order-1'));
    expect(server.queryParameters, {'language': 'fr'});
    expect((card.stage, card.percent, card.detail), ('RIDER_COMING', 74, 'Arrivée estimée 12:42 – 12:47'));
  });

  test('a booking has its own card, list and address', () async {
    const booking = (subject: ProgressSubject.booking, id: 'booking-1');
    const bookings = '/api/v1/customer/booking-progress';
    server.nextResponse = {
      'bookingId': 'booking-1',
      'stage': 'TABLE_SOON',
      'percent': 0,
      'headline': 'Votre table chez Chez Awa',
      'detail': '20:00 · 4 personnes',
      'countdownTo': 5000,
      'shownUntil': 9000,
      'updatedAt': 1000,
    };

    final card = await api.card(booking, language: 'fr');

    expect(server.path, '$bookings/booking-1');
    expect((card.target, card.countdownTo, card.shownUntil), (booking, 5000, 9000));

    server.nextResponse = ['booking-1'];
    expect(await api.currentBookings(), ['booking-1']);
    expect(server.path, bookings);

    await api.register(
      const OrderProgressToken(value: 'cc', target: booking),
      environment: 'SANDBOX',
    );
    expect(server.path, '$bookings/booking-1/iphone');
  });

  test('registers the phone and an order on their own addresses', () async {
    await api.register(const OrderProgressToken(value: 'aa'), environment: 'SANDBOX');
    await api.register(
      const OrderProgressToken(value: 'bb', target: (subject: ProgressSubject.order, id: 'order-1')),
      environment: 'SANDBOX',
    );

    expect(server.requests.map((request) => request.path), ['$root/iphone', '$root/order-1/iphone']);
    expect(server.body, {'token': 'bb', 'environment': 'SANDBOX'});
  });
}
