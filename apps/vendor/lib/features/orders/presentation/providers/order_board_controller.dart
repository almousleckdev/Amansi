import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/api_page.dart';
import '../../data/order_repository.dart';
import '../../data/order_status.dart';
import '../../data/vendor_order.dart';
import 'order_board.dart';

class OrderBoardController extends AutoDisposeAsyncNotifier<OrderBoard> {
  static const _pageSize = 50;
  static const _patience = Duration(seconds: 20);

  int _answers = 0;
  bool _refreshing = false;

  @override
  Future<OrderBoard> build() async => OrderBoard(orders: await _load(ref.watch(orderRepositoryProvider)));

  Future<List<VendorOrder>> _load(OrderRepository repository) async {
    final found = <String, VendorOrder>{};
    ApiPage<VendorOrder> page;
    var next = 0;
    do {
      page = await repository
          .list(statuses: OrderStatus.open, newestFirst: false, page: next++, size: _pageSize)
          .timeout(_patience);
      for (final order in page.items) {
        found[order.id] = order;
      }
    } while (page.hasMore);
    return found.values.toList();
  }

  Future<void> refresh() async {
    if (_refreshing || state.isLoading) return;
    _refreshing = true;
    final link = ref.keepAlive();
    final answersBefore = _answers;
    try {
      final orders = await _load(ref.read(orderRepositoryProvider));
      if (answersBefore == _answers) state = AsyncData(OrderBoard(orders: orders));
    } catch (error) {
      final known = state.valueOrNull;
      if (known != null) state = AsyncData(known.outdated());
      if (error is! ApiException && error is! TimeoutException) rethrow;
    } finally {
      _refreshing = false;
      link.close();
    }
  }

  Future<void> apply(Future<VendorOrder> Function(OrderRepository orders) answer) async {
    final link = ref.keepAlive();
    try {
      final answered = await answer(ref.read(orderRepositoryProvider));
      _answers++;
      final known = state.valueOrNull;
      if (known != null) state = AsyncData(known.withAnswered(answered));
    } on ApiException catch (failure) {
      if (failure.kind == ApiErrorKind.conflict) await refresh();
      rethrow;
    } finally {
      link.close();
    }
  }
}
