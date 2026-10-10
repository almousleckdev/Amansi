import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../dispatch/data/history_outcome.dart';
import 'history_list_state.dart';

class HistoryListController extends AutoDisposeFamilyAsyncNotifier<HistoryListState, HistoryOutcome> {
  static const pageSize = 20;

  @override
  Future<HistoryListState> build(HistoryOutcome arg) async {
    final page = await ref.read(dispatchRepositoryProvider).history(arg, size: pageSize);
    return HistoryListState(items: page.items, nextPage: 1, hasMore: page.hasMore);
  }

  Future<void> remove(String deliveryId) async {
    await ref.read(dispatchRepositoryProvider).removeFromHistory(deliveryId);
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [
          for (final entry in current.items)
            if (entry.deliveryId != deliveryId) entry,
        ],
      ),
    );
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final page = await ref.read(dispatchRepositoryProvider).history(arg, page: current.nextPage, size: pageSize);
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...page.items],
          nextPage: current.nextPage + 1,
          hasMore: page.hasMore,
          loadingMore: false,
        ),
      );
    } on ApiException {
      state = AsyncData(current.copyWith(loadingMore: false));
      rethrow;
    }
  }
}

final historyListProvider = AsyncNotifierProvider.autoDispose
    .family<HistoryListController, HistoryListState, HistoryOutcome>(HistoryListController.new);
