import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../application/to_review.dart';
import '../../data/order_status.dart';
import 'order_history_provider.dart';

final toReviewProvider = FutureProvider.autoDispose<ToReview>((ref) async {
  final reviews = ref.watch(orderReviewRepositoryProvider);
  final page = await ref.watch(orderHistoryProvider.future);
  final (mine, visits) = await (reviews.mine(), reviews.visitsToReview()).wait;
  final reviewed = {for (final review in mine) review.orderId};
  return ToReview(
    visits: visits,
    orders: [
      for (final order in page.items)
        if (order.status == OrderStatus.delivered && !reviewed.contains(order.id)) order,
    ],
  );
});
