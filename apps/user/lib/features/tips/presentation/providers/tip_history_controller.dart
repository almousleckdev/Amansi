import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import 'tip_history_state.dart';

class TipHistoryController extends AutoDisposeAsyncNotifier<TipHistoryState> {
  @override
  Future<TipHistoryState> build() async {
    final page = await ref.read(tipRepositoryProvider).history(page: 0);
    return TipHistoryState(items: page.items, hasMore: page.hasMore, page: 0);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final next = await ref.read(tipRepositoryProvider).history(page: current.page + 1);
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...next.items],
          hasMore: next.hasMore,
          page: current.page + 1,
          loadingMore: false,
        ),
      );
    } catch (_) {
      state = AsyncData(current.copyWith(loadingMore: false));
    }
  }
}

final tipHistoryProvider = AsyncNotifierProvider.autoDispose<TipHistoryController, TipHistoryState>(
  TipHistoryController.new,
);
