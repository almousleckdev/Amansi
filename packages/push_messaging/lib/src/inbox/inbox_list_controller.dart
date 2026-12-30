import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'inbox_list_state.dart';
import 'notification_inbox.dart';

abstract class InboxListController<T> extends AutoDisposeAsyncNotifier<InboxListState<T>> {
  static const pageSize = 20;

  NotificationInbox<T> get inbox;

  void onAllRead();

  @override
  Future<InboxListState<T>> build() async {
    final page = await inbox.page(size: pageSize);
    return InboxListState(items: page.items, nextPage: 1, hasMore: page.hasMore);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final page = await inbox.page(page: current.nextPage, size: pageSize);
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

  Future<void> markAllRead() async {
    try {
      await inbox.markAllRead();
    } on ApiException {
      return;
    }
    onAllRead();
  }
}
