import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/order_tracking.dart';
import 'order_tracking_provider.dart';

final liveOrderTrackingProvider = Provider.autoDispose.family<AsyncValue<OrderTracking>, String>((ref, orderId) {
  final base = ref.watch(orderTrackingProvider(orderId));
  final tracking = base.valueOrNull;
  final delivery = tracking?.delivery;
  if (tracking == null || delivery == null || tracking.stage.isClosed) return base;

  ref.listen(liveRiderProvider(delivery.id), (previous, next) {
    final before = previous?.valueOrNull;
    final after = next.valueOrNull;
    if (after == null) return;
    final statusChanged = after.status != null && after.status != before?.status && after.status != delivery.status;
    if (statusChanged || (after.ended != null && before?.ended == null)) {
      ref.invalidate(orderTrackingProvider(orderId));
    }
  });

  final position = ref.watch(liveRiderProvider(delivery.id)).valueOrNull?.position;
  if (position == null || base.hasError) return base;
  return AsyncData(OrderTracking(order: tracking.order, delivery: delivery.withDriverPosition(position)));
});
