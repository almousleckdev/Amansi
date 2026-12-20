import 'package:amansi_realtime/amansi_realtime.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RealtimeBackoff', () {
    test('starts at one second and doubles', () {
      const backoff = RealtimeBackoff();

      expect(backoff.delay(0), const Duration(seconds: 1));
      expect(backoff.delay(1), const Duration(seconds: 2));
      expect(backoff.delay(2), const Duration(seconds: 4));
      expect(backoff.delay(4), const Duration(seconds: 16));
    });

    test('never waits longer than the maximum', () {
      const backoff = RealtimeBackoff();

      expect(backoff.delay(5), const Duration(seconds: 30));
      expect(backoff.delay(10000), const Duration(seconds: 30));
    });

    test('takes the first and the maximum delay from the caller', () {
      const backoff = RealtimeBackoff(first: Duration(milliseconds: 500), maximum: Duration(seconds: 3));

      expect(backoff.delay(0), const Duration(milliseconds: 500));
      expect(backoff.delay(3), const Duration(seconds: 3));
    });

    test('a negative attempt is treated as the first', () {
      expect(const RealtimeBackoff().delay(-3), const Duration(seconds: 1));
    });
  });

  group('realtimeSocketUrl', () {
    test('a plain server gets a plain socket', () {
      expect(realtimeSocketUrl('http://localhost:8080', '/ws'), 'ws://localhost:8080/ws');
    });

    test('a secure server gets a secure socket', () {
      expect(realtimeSocketUrl('https://api.example.test', '/ws'), 'wss://api.example.test/ws');
    });

    test('a trailing slash is not doubled', () {
      expect(realtimeSocketUrl('https://api.example.test/', '/ws'), 'wss://api.example.test/ws');
    });
  });

  group('RealtimeTicket', () {
    test('reads the ticket endpoint and lifetime', () {
      final ticket = RealtimeTicket.fromJson({'ticket': 'abc', 'expiresInSeconds': 30, 'endpoint': '/ws'});

      expect(ticket.ticket, 'abc');
      expect(ticket.expiresInSeconds, 30);
      expect(ticket.endpoint, '/ws');
    });

    test('ignores the fields it does not know', () {
      final ticket = RealtimeTicket.fromJson({
        'ticket': 'abc',
        'expiresInSeconds': 30,
        'endpoint': '/ws',
        'partyTopic': '/topic/chat.party.CUSTOMER.1',
      });

      expect(ticket.ticket, 'abc');
    });
  });
}
