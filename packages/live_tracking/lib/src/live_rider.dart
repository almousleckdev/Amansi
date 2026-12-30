import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'geo_position_dto.dart';
import 'live_end_reason.dart';

class LiveRider {
  const LiveRider({this.position, this.recordedAt, this.receivedAt, this.connected = false, this.status, this.ended});

  static const staleAfter = Duration(seconds: 20);

  final GeoPositionDto? position;
  final DateTime? recordedAt;
  final DateTime? receivedAt;
  final bool connected;
  final DeliveryStatus? status;
  final LiveEndReason? ended;

  bool isStale(DateTime now) {
    final received = receivedAt;
    return ended == null && received != null && now.difference(received) > staleAfter;
  }

  LiveRider copyWith({
    GeoPositionDto? position,
    DateTime? recordedAt,
    DateTime? receivedAt,
    bool? connected,
    DeliveryStatus? status,
    LiveEndReason? ended,
  }) => LiveRider(
    position: position ?? this.position,
    recordedAt: recordedAt ?? this.recordedAt,
    receivedAt: receivedAt ?? this.receivedAt,
    connected: connected ?? this.connected,
    status: status ?? this.status,
    ended: ended ?? this.ended,
  );
}
