import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/application/live_rider.dart';
import 'package:user_app/features/orders/data/live_end_reason.dart';

void main() {
  final received = DateTime.utc(2026, 10, 18, 10);

  test('a rider whose position has never arrived is not stale', () {
    expect(const LiveRider().isStale(received.add(const Duration(minutes: 5))), isFalse);
  });

  test('a rider is fresh up to 20 seconds after the last position', () {
    final rider = LiveRider(receivedAt: received);

    expect(rider.isStale(received), isFalse);
    expect(rider.isStale(received.add(const Duration(seconds: 20))), isFalse);
  });

  test('a rider is stale once more than 20 seconds went by without a position', () {
    final rider = LiveRider(receivedAt: received);

    expect(rider.isStale(received.add(const Duration(seconds: 21))), isTrue);
  });

  test('a delivery that ended is never stale', () {
    final rider = LiveRider(receivedAt: received, ended: LiveEndReason.delivered);

    expect(rider.isStale(received.add(const Duration(minutes: 5))), isFalse);
  });

  test('a new position keeps what was known and renews the arrival time', () {
    final first = LiveRider(receivedAt: received, connected: true);

    final next = first.copyWith(receivedAt: received.add(const Duration(seconds: 30)));

    expect(next.connected, isTrue);
    expect(next.receivedAt, received.add(const Duration(seconds: 30)));
  });
}
