import 'dart:convert';

import 'package:amansi_realtime/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/application/live_rider.dart';
import 'package:user_app/features/orders/data/delivery_status.dart';
import 'package:user_app/features/orders/data/live_end_reason.dart';
import 'package:user_app/features/orders/presentation/providers/live_connection_registry_provider.dart';
import 'package:user_app/features/orders/presentation/providers/live_rider_provider.dart';
import 'package:user_app/features/orders/presentation/providers/rider_topic_connection_provider.dart';

String position(String deliveryId, double latitude, String recordedAt) => jsonEncode({
  'type': 'POSITION',
  'deliveryId': deliveryId,
  'latitude': latitude,
  'longitude': -8.0,
  'accuracyMeters': 6,
  'recordedAt': recordedAt,
});

void main() {
  late FakeTopicConnection connection;
  late ProviderContainer container;
  late List<LiveRider> seen;

  setUp(() {
    connection = FakeTopicConnection();
    container = ProviderContainer(
      overrides: [riderTopicConnectionProvider.overrideWith((ref, deliveryId) => connection)],
    );
    addTearDown(container.dispose);
    seen = [];
    container.listen(liveRiderProvider('d-1'), (_, next) {
      final value = next.valueOrNull;
      if (value != null) seen.add(value);
    });
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('opens the connection as soon as it is watched', () async {
    await settle();

    expect(connection.starts, 1);
    expect(container.read(liveRiderProvider('d-1')).valueOrNull?.position, isNull);
    expect(container.read(liveRiderProvider('d-1')).valueOrNull?.connected, isFalse);
  });

  test('follows the connection going up and down', () async {
    connection.setConnected(true);
    await settle();
    expect(seen.last.connected, isTrue);
    expect(container.read(liveConnectionRegistryProvider).isConnected('d-1'), isTrue);

    connection.setConnected(false);
    await settle();
    expect(seen.last.connected, isFalse);
    expect(container.read(liveConnectionRegistryProvider).isConnected('d-1'), isFalse);
  });

  test('keeps the latest position of the rider', () async {
    connection.receive(position('d-1', 12.65, '2026-10-18T10:00:04Z'));
    await settle();
    connection.receive(position('d-1', 12.66, '2026-10-18T10:00:08Z'));
    await settle();

    expect(seen.last.position!.latitude, 12.66);
    expect(seen.last.recordedAt, DateTime.utc(2026, 10, 18, 10, 0, 8));
  });

  test('ignores a position older than the one it already has', () async {
    connection.receive(position('d-1', 12.66, '2026-10-18T10:00:08Z'));
    await settle();

    connection.receive(position('d-1', 12.65, '2026-10-18T10:00:04Z'));
    connection.receive(position('d-1', 12.67, '2026-10-18T10:00:08Z'));
    await settle();

    expect(seen.last.position!.latitude, 12.66);
  });

  test('ignores events of another delivery', () async {
    connection.receive(position('d-2', 12.9, '2026-10-18T10:00:04Z'));
    await settle();

    expect(container.read(liveRiderProvider('d-1')).valueOrNull?.position, isNull);
  });

  test('ignores frames that are not events', () async {
    connection.receive('garbage');
    connection.receive('{"type":"WEATHER","deliveryId":"d-1"}');
    await settle();

    expect(container.read(liveRiderProvider('d-1')).valueOrNull?.position, isNull);
  });

  test('remembers the last status of the delivery', () async {
    connection.receive(jsonEncode({'type': 'STATUS', 'deliveryId': 'd-1', 'status': 'PICKED_UP'}));
    await settle();

    expect(seen.last.status, DeliveryStatus.pickedUp);
  });

  test('remembers how the delivery ended and keeps the last position', () async {
    connection.receive(position('d-1', 12.65, '2026-10-18T10:00:04Z'));
    connection.receive(jsonEncode({'type': 'ENDED', 'deliveryId': 'd-1', 'reason': 'DELIVERED'}));
    await settle();

    expect(seen.last.ended, LiveEndReason.delivered);
    expect(seen.last.position!.latitude, 12.65);
  });

  test('closes the connection when nobody watches any more', () async {
    connection.setConnected(true);
    await settle();

    container.dispose();
    await settle();

    expect(connection.stops, greaterThanOrEqualTo(1));
  });
}
