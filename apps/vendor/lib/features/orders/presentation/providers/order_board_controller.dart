import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../restaurant/presentation/providers/day_figures_provider.dart';
import '../../../table_service/data/table_service_repository.dart';
import '../../../table_service/data/table_visit.dart';
import '../../../table_service/presentation/providers/dining_room_provider.dart';
import '../../../table_service/presentation/providers/table_visit_provider.dart';
import '../../data/board_order.dart';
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
  Future<OrderBoard> build() async {
    ref.watch(orderRepositoryProvider);
    ref.watch(tableServiceRepositoryProvider);
    return OrderBoard(orders: await _load());
  }

  Future<List<BoardOrder>> _load() async {
    final found = await Future.wait<List<BoardOrder>>([
      _loadDeliveries(ref.read(orderRepositoryProvider)),
      ref.read(tableServiceRepositoryProvider).ordersInProgress().timeout(_patience),
    ]);
    return [...found.first, ...found.last];
  }

  Future<List<VendorOrder>> _loadDeliveries(OrderRepository repository) async {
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
      final orders = await _load();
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

  Future<void> apply(Future<VendorOrder> Function(OrderRepository orders) answer) => _answer(() async {
    final answered = await answer(ref.read(orderRepositoryProvider));
    return (OrderBoard known) => known.withAnswered(answered);
  });

  Future<void> applyAtTable(Future<TableVisit> Function(TableServiceRepository tables) answer) => changeTable(
    (tables) => _answer(() async {
      final visit = await answer(tables);
      return (OrderBoard known) => known.withVisit(visit);
    }),
  );

  Future<void> changeTable(Future<void> Function(TableServiceRepository tables) change) async {
    final link = ref.keepAlive();
    try {
      await change(ref.read(tableServiceRepositoryProvider));
    } finally {
      ref.invalidate(tableVisitProvider);
      ref.invalidate(diningRoomProvider);
      ref.invalidate(dayFiguresProvider);
      link.close();
    }
  }

  Future<void> _answer(Future<OrderBoard Function(OrderBoard known)> Function() send) async {
    final link = ref.keepAlive();
    try {
      final answered = await send();
      _answers++;
      final known = state.valueOrNull;
      if (known != null) state = AsyncData(answered(known));
    } on ApiException catch (failure) {
      if (failure.kind == ApiErrorKind.conflict) await refresh();
      rethrow;
    } finally {
      link.close();
    }
  }
}
