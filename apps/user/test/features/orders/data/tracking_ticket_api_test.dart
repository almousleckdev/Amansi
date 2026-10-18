import 'package:amansi_realtime/amansi_realtime.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/data/tracking_ticket_api.dart';

import '../../../support/recording_http_adapter.dart';

void main() {
  late RecordingHttpAdapter adapter;
  late TrackingTicketApi api;

  setUp(() {
    adapter = RecordingHttpAdapter();
    api = TrackingTicketApi(adapter.client);
  });

  test('asks the customer endpoint for a ticket', () async {
    adapter.nextResponse = {'ticket': 'abc', 'expiresInSeconds': 30, 'endpoint': '/ws'};

    final ticket = await api.ticket();

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/delivery-tracking/ws-ticket');
    expect(ticket.ticket, 'abc');
    expect(ticket.expiresInSeconds, 30);
    expect(ticket.endpoint, '/ws');
  });

  test('an expired login is told apart from a temporary failure', () async {
    adapter
      ..statusCode = 401
      ..nextResponse = {'code': 'SESSION_REPLACED', 'detail': 'signed in elsewhere'};
    final unauthorized = await api
        .ticket()
        .then<RealtimeTicketException?>((_) => null)
        .catchError((Object e) => e as RealtimeTicketException);

    adapter
      ..statusCode = 503
      ..nextResponse = {'detail': 'down'};
    final temporary = await api
        .ticket()
        .then<RealtimeTicketException?>((_) => null)
        .catchError((Object e) => e as RealtimeTicketException);

    expect(unauthorized, isNotNull);
    expect(unauthorized!.unauthorized, isTrue);
    expect(temporary, isNotNull);
    expect(temporary!.unauthorized, isFalse);
  });
}
