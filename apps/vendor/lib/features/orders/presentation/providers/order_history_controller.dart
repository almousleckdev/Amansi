import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/order_page.dart';
import '../../data/order_status.dart';
import 'order_history.dart';

class OrderHistoryController extends AutoDisposeAsyncNotifier<OrderHistory> {
  static const _pageSize = 20;

  @override
  Future<OrderHistory> build() async => OrderHistory.first(await _load(0));

  Future<OrderPage> _load(int page) => ref
      .read(orderRepositoryProvider)
      .list(statuses: OrderStatus.closed, newestFirst: true, page: page, size: _pageSize);

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;
    final link = ref.keepAlive();
    state = AsyncData(current.loading(true));
    try {
      state = AsyncData(current.followedBy(await _load(current.page + 1)));
    } on ApiException {
      state = AsyncData(current.loading(false));
    } finally {
      link.close();
    }
  }
}
