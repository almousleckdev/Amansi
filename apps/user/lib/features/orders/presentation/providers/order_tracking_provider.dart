import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../application/order_tracking.dart';
import '../../data/order_status.dart';

const _trackingRefreshInterval = Duration(seconds: 4);

final orderTrackingProvider = FutureProvider.autoDispose.family<OrderTracking, String>((ref, orderId) async {
  final order = await ref.watch(orderRepositoryProvider).get(orderId);
  final delivery = order.status == OrderStatus.readyForPickup
      ? await ref.watch(deliveryTrackingRepositoryProvider).fetch(orderId)
      : null;
  final tracking = OrderTracking(order: order, delivery: delivery);
  if (!tracking.stage.isClosed) {
    final timer = Timer(_trackingRefreshInterval, ref.invalidateSelf);
    ref.onDispose(timer.cancel);
  }
  return tracking;
});
