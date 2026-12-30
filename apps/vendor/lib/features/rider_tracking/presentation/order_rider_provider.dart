import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/network_providers.dart';
import '../data/order_rider.dart';

const orderRiderRefreshInterval = Duration(seconds: 20);

final orderRiderProvider = FutureProvider.autoDispose.family<OrderRider?, String>((ref, orderId) async {
  void refreshLater() {
    final timer = Timer(orderRiderRefreshInterval, ref.invalidateSelf);
    ref.onDispose(timer.cancel);
  }

  try {
    final rider = await ref.watch(orderRiderRepositoryProvider).find(orderId);
    refreshLater();
    return rider;
  } on ApiException catch (failure) {
    if (failure.isTemporary) refreshLater();
    rethrow;
  }
});
