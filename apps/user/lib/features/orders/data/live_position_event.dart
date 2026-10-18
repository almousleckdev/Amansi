import 'geo_position_dto.dart';
import 'live_tracking_event.dart';

class LivePositionEvent extends LiveTrackingEvent {
  const LivePositionEvent({
    required String deliveryId,
    required this.position,
    required this.recordedAt,
    required this.accuracyMeters,
  }) : super(deliveryId);

  final GeoPositionDto position;
  final DateTime recordedAt;
  final double accuracyMeters;
}
