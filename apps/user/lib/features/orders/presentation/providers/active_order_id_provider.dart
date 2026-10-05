import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';

const _activeOrderRefreshInterval = Duration(seconds: 30);

final activeOrderIdProvider = FutureProvider.autoDispose<String?>((ref) async {
  final timer = Timer(_activeOrderRefreshInterval, ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  final page = await ref.watch(orderRepositoryProvider).list(size: 10);
  for (final order in page.items) {
    if (order.status.isActive) return order.id;
  }
  return null;
});
