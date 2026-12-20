import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../application/order_tracking.dart';
import '../../data/order_status.dart';
import 'live_connection_registry_provider.dart';

const trackingFallbackRefreshInterval = Duration(seconds: 5);
const trackingLiveRefreshInterval = Duration(seconds: 20);

final orderTrackingProvider = FutureProvider.autoDispose.family<OrderTracking, String>((ref, orderId) async {
  final order = await ref.watch(orderRepositoryProvider).get(orderId);
  final delivery = order.status == OrderStatus.readyForPickup
      ? await ref.watch(deliveryTrackingRepositoryProvider).fetch(orderId)
      : null;
  final tracking = OrderTracking(order: order, delivery: delivery);
  if (!tracking.stage.isClosed) {
    final deliveryId = delivery?.id;
    final live = deliveryId != null && ref.read(liveConnectionRegistryProvider).isConnected(deliveryId);
    final timer = Timer(live ? trackingLiveRefreshInterval : trackingFallbackRefreshInterval, ref.invalidateSelf);
    ref.onDispose(timer.cancel);
  }
  return tracking;
});
