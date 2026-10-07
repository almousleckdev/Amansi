import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/order_review_dto.dart';

final orderReviewProvider = FutureProvider.autoDispose.family<OrderReviewDto?, String>(
  (ref, orderId) => ref.watch(orderReviewRepositoryProvider).find(orderId),
);
