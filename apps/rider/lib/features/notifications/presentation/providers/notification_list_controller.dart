import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import 'notification_list_state.dart';
import 'unread_count_provider.dart';

class NotificationListController extends AutoDisposeAsyncNotifier<NotificationListState> {
  static const pageSize = 20;

  @override
  Future<NotificationListState> build() async {
    final page = await ref.read(notificationsRepositoryProvider).page(size: pageSize);
    return NotificationListState(items: page.items, nextPage: 1, hasMore: page.hasMore);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final page = await ref.read(notificationsRepositoryProvider).page(page: current.nextPage, size: pageSize);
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
      await ref.read(notificationsRepositoryProvider).markAllRead();
    } on ApiException {
      return;
    }
    ref.invalidate(unreadCountProvider);
  }
}

final notificationListProvider = AsyncNotifierProvider.autoDispose<NotificationListController, NotificationListState>(
  NotificationListController.new,
);
