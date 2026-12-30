import 'live_end_reason.dart';
import 'live_tracking_event.dart';

class LiveEndedEvent extends LiveTrackingEvent {
  const LiveEndedEvent({required String deliveryId, required this.reason}) : super(deliveryId);

  final LiveEndReason reason;
}
