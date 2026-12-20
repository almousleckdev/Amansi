import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/data/delivery_status.dart';
import 'package:user_app/features/orders/data/live_end_reason.dart';
import 'package:user_app/features/orders/data/live_ended_event.dart';
import 'package:user_app/features/orders/data/live_position_event.dart';
import 'package:user_app/features/orders/data/live_status_event.dart';
import 'package:user_app/features/orders/data/live_tracking_event_parser.dart';

String frame(Map<String, Object?> json) => jsonEncode(json);

void main() {
  test('reads a position', () {
    final event = LiveTrackingEventParser.parse(
      frame({
        'type': 'POSITION',
        'deliveryId': 'd-1',
        'latitude': 12.65,
        'longitude': -8.01,
        'accuracyMeters': 7.5,
        'recordedAt': '2026-10-18T10:00:04Z',
        'headingDegrees': 90.0,
      }),
    );

    expect(event, isA<LivePositionEvent>());
    final position = event as LivePositionEvent;
    expect(position.deliveryId, 'd-1');
    expect(position.position.latitude, 12.65);
    expect(position.position.longitude, -8.01);
    expect(position.accuracyMeters, 7.5);
    expect(position.recordedAt, DateTime.utc(2026, 10, 18, 10, 0, 4));
  });

  test('reads a position that has only the required fields', () {
    final event = LiveTrackingEventParser.parse(
      frame({
        'type': 'POSITION',
        'deliveryId': 'd-1',
        'latitude': 12,
        'longitude': -8,
        'accuracyMeters': 5,
        'recordedAt': '2026-10-18T10:00:04.250Z',
      }),
    );

    expect((event as LivePositionEvent).position.latitude, 12.0);
  });

  test('reads a status', () {
    final event = LiveTrackingEventParser.parse(
      frame({'type': 'STATUS', 'deliveryId': 'd-1', 'status': 'PICKED_UP', 'occurredAt': '2026-10-18T10:00:04Z'}),
    );

    expect((event as LiveStatusEvent).status, DeliveryStatus.pickedUp);
  });

  test('reads the end of a delivery', () {
    final delivered = LiveTrackingEventParser.parse(
      frame({'type': 'ENDED', 'deliveryId': 'd-1', 'reason': 'DELIVERED'}),
    );
    final cancelled = LiveTrackingEventParser.parse(
      frame({'type': 'ENDED', 'deliveryId': 'd-1', 'reason': 'CANCELLED'}),
    );

    expect((delivered as LiveEndedEvent).reason, LiveEndReason.delivered);
    expect((cancelled as LiveEndedEvent).reason, LiveEndReason.cancelled);
  });

  test('ignores an unknown kind of event', () {
    expect(LiveTrackingEventParser.parse(frame({'type': 'WEATHER', 'deliveryId': 'd-1'})), isNull);
  });

  test('ignores a status it does not know', () {
    expect(
      LiveTrackingEventParser.parse(frame({'type': 'STATUS', 'deliveryId': 'd-1', 'status': 'TELEPORTING'})),
      isNull,
    );
  });

  test('ignores an end for an unknown reason', () {
    expect(LiveTrackingEventParser.parse(frame({'type': 'ENDED', 'deliveryId': 'd-1', 'reason': 'LOST'})), isNull);
  });

  test('ignores a position with missing or wrong fields', () {
    expect(LiveTrackingEventParser.parse(frame({'type': 'POSITION', 'deliveryId': 'd-1'})), isNull);
    expect(
      LiveTrackingEventParser.parse(
        frame({
          'type': 'POSITION',
          'deliveryId': 'd-1',
          'latitude': 'north',
          'longitude': -8,
          'accuracyMeters': 5,
          'recordedAt': '2026-10-18T10:00:04Z',
        }),
      ),
      isNull,
    );
    expect(
      LiveTrackingEventParser.parse(
        frame({
          'type': 'POSITION',
          'deliveryId': 'd-1',
          'latitude': 12,
          'longitude': -8,
          'accuracyMeters': 5,
          'recordedAt': 'yesterday',
        }),
      ),
      isNull,
    );
  });

  test('ignores an event that names no delivery', () {
    expect(LiveTrackingEventParser.parse(frame({'type': 'STATUS', 'status': 'PICKED_UP'})), isNull);
    expect(LiveTrackingEventParser.parse(frame({'type': 'STATUS', 'deliveryId': 7, 'status': 'PICKED_UP'})), isNull);
  });

  test('ignores anything that is not an event', () {
    expect(LiveTrackingEventParser.parse('not json'), isNull);
    expect(LiveTrackingEventParser.parse('[1,2,3]'), isNull);
    expect(LiveTrackingEventParser.parse('"text"'), isNull);
    expect(LiveTrackingEventParser.parse(''), isNull);
  });
}
