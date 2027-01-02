import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../home/presentation/providers/nearby_storefront_list_provider.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import '../../application/orders_to_repeat.dart';
import '../../data/order_dto.dart';
import 'order_history_provider.dart';

final favouriteOrdersProvider = FutureProvider.autoDispose<List<OrderDto>>((ref) async {
  if (!ref.watch(isSignedInProvider)) return const [];
  final nearby = await ref.watch(nearbyStorefrontListProvider.future);
  final history = await ref.watch(orderHistoryProvider.future);
  return ordersToRepeat(history.items, {
    for (final place in nearby)
      if (place.canOrder) place.id,
  });
});
