import 'package:amansi_realtime/amansi_realtime.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/refused_tickets.dart';

StompTopicConnection _connectionWith(RefusedTickets tickets) => StompTopicConnection(
  tickets: tickets,
  serverUrl: 'http://localhost:1',
  topic: '/topic/tracking.delivery.1',
  backoff: const RealtimeBackoff(first: Duration(seconds: 1), maximum: Duration(seconds: 8)),
);

void main() {
  test('stops for good when the login is refused', () {
    fakeAsync((async) {
      final tickets = RefusedTickets(unauthorized: true);
      final connection = _connectionWith(tickets);

      connection.start();
      async.elapse(const Duration(minutes: 10));

      expect(tickets.asked, 1);
      expect(connection.isConnected, isFalse);
    });
  });

  test('asks for a new ticket again, with a growing delay, when the ticket could not be fetched', () {
    fakeAsync((async) {
      final tickets = RefusedTickets(unauthorized: false);
      final connection = _connectionWith(tickets);

      connection.start();
      async.flushMicrotasks();
      expect(tickets.asked, 1);
      async.elapse(const Duration(milliseconds: 1100));
      expect(tickets.asked, 2);
      async.elapse(const Duration(milliseconds: 1800));
      expect(tickets.asked, 2);
      async.elapse(const Duration(milliseconds: 300));
      expect(tickets.asked, 3);
    });
  });

  test('stops asking once it is stopped', () {
    fakeAsync((async) {
      final tickets = RefusedTickets(unauthorized: false);
      final connection = _connectionWith(tickets);
      connection.start();
      async.elapse(const Duration(seconds: 20));
      final askedWhileRunning = tickets.asked;

      connection.stop();
      async.elapse(const Duration(minutes: 5));

      expect(askedWhileRunning, greaterThan(2));
      expect(tickets.asked, askedWhileRunning);
      expect(connection.isConnected, isFalse);
    });
  });

  test('is not connected before it is started', () {
    expect(_connectionWith(RefusedTickets(unauthorized: false)).isConnected, isFalse);
  });
}
