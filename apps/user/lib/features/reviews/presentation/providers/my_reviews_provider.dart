import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../orders/data/order_review_dto.dart';

final myReviewsProvider = FutureProvider.autoDispose<List<OrderReviewDto>>((ref) {
  return ref.watch(orderReviewRepositoryProvider).mine();
});
