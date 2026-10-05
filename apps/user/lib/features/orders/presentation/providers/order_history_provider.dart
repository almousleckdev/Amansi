import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/order_repository.dart';

final orderHistoryProvider = FutureProvider.autoDispose<OrderPage>((ref) {
  return ref.watch(orderRepositoryProvider).list(size: 50);
});
