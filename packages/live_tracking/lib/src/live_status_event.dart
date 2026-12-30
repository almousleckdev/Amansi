import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'live_tracking_event.dart';

class LiveStatusEvent extends LiveTrackingEvent {
  const LiveStatusEvent({required String deliveryId, required this.status}) : super(deliveryId);

  final DeliveryStatus status;
}
