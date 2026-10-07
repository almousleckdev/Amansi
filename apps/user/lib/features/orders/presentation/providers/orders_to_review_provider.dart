import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/order_status.dart';
import '../../data/order_dto.dart';
import 'order_history_provider.dart';

final ordersToReviewProvider = FutureProvider.autoDispose<List<OrderDto>>((ref) async {
  final page = await ref.watch(orderHistoryProvider.future);
  final reviews = await ref.watch(orderReviewRepositoryProvider).mine();
  final reviewed = {for (final review in reviews) review.orderId};
  return [
    for (final order in page.items)
      if (order.status == OrderStatus.delivered && !reviewed.contains(order.id)) order,
  ];
});
