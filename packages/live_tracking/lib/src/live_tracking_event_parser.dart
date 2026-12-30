import 'dart:convert';

import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'geo_position_dto.dart';
import 'live_end_reason.dart';
import 'live_ended_event.dart';
import 'live_position_event.dart';
import 'live_status_event.dart';
import 'live_tracking_event.dart';

class LiveTrackingEventParser {
  const LiveTrackingEventParser._();

  static LiveTrackingEvent? parse(String frame) {
    try {
      final json = jsonDecode(frame);
      if (json is! Map<String, dynamic>) return null;
      final deliveryId = json['deliveryId'];
      if (deliveryId is! String) return null;
      return switch (json['type']) {
        'POSITION' => _position(deliveryId, json),
        'STATUS' => _status(deliveryId, json),
        'ENDED' => _ended(deliveryId, json),
        _ => null,
      };
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  static LiveTrackingEvent? _position(String deliveryId, Map<String, dynamic> json) {
    final recordedAt = DateTime.tryParse(json['recordedAt'] as String? ?? '');
    if (recordedAt == null) return null;
    return LivePositionEvent(
      deliveryId: deliveryId,
      position: GeoPositionDto.fromJson(json),
      recordedAt: recordedAt,
      accuracyMeters: (json['accuracyMeters'] as num).toDouble(),
    );
  }

  static LiveTrackingEvent? _status(String deliveryId, Map<String, dynamic> json) {
    final status = DeliveryStatus.tryParse(json['status'] as String? ?? '');
    return status == null ? null : LiveStatusEvent(deliveryId: deliveryId, status: status);
  }

  static LiveTrackingEvent? _ended(String deliveryId, Map<String, dynamic> json) {
    final reason = LiveEndReason.parse(json['reason'] as String?);
    return reason == null ? null : LiveEndedEvent(deliveryId: deliveryId, reason: reason);
  }
}
