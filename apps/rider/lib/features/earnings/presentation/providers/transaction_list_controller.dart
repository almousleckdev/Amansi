import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import 'transaction_list_state.dart';

class TransactionListController extends AutoDisposeAsyncNotifier<TransactionListState> {
  static const pageSize = 20;

  @override
  Future<TransactionListState> build() async {
    final page = await ref.read(earningsRepositoryProvider).transactions(size: pageSize);
    return TransactionListState(items: page.items, nextPage: 1, hasMore: page.hasMore);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final page = await ref.read(earningsRepositoryProvider).transactions(page: current.nextPage, size: pageSize);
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

final transactionListProvider = AsyncNotifierProvider.autoDispose<TransactionListController, TransactionListState>(
  TransactionListController.new,
);
