import 'dart:async';

import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../application/order_tracking.dart';
import '../../data/order_status.dart';

const trackingFallbackRefreshInterval = Duration(seconds: 5);
const trackingLiveRefreshInterval = Duration(seconds: 20);
const trackingRetryInterval = trackingFallbackRefreshInterval;

final orderTrackingProvider = FutureProvider.autoDispose.family<OrderTracking, String>((ref, orderId) async {
  void refreshAfter(Duration delay) {
    final timer = Timer(delay, ref.invalidateSelf);
    ref.onDispose(timer.cancel);
  }

  try {
    final order = await ref.watch(orderRepositoryProvider).get(orderId);
    final delivery = order.status == OrderStatus.readyForPickup
        ? await ref.watch(deliveryTrackingRepositoryProvider).fetch(orderId)
        : null;
    final tracking = OrderTracking(order: order, delivery: delivery);
    if (!tracking.stage.isClosed) {
      final deliveryId = delivery?.id;
      final live = deliveryId != null && ref.read(liveConnectionRegistryProvider).isConnected(deliveryId);
      refreshAfter(live ? trackingLiveRefreshInterval : trackingFallbackRefreshInterval);
    }
    return tracking;
  } on ApiException catch (failure) {
    if (failure.isTemporary) refreshAfter(trackingRetryInterval);
    rethrow;
  }
});
