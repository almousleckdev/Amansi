import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'inbox_notification.dart';
import 'inbox_page.dart';
import 'inbox_provider.dart';
import 'notification_inbox.dart';

class InboxListController<T> extends PagedListController<InboxNotification<T>> {
  InboxListController({required this.inbox, required this.unreadCount});

  static InboxProvider<T> provider<T>({
    required ProviderListenable<NotificationInbox<T>> inbox,
    required ProviderOrFamily unreadCount,
  }) => AsyncNotifierProvider.autoDispose(() => InboxListController(inbox: inbox, unreadCount: unreadCount));

  final ProviderListenable<NotificationInbox<T>> inbox;
  final ProviderOrFamily unreadCount;

  @override
  Future<InboxPage<T>> loadPage(int page) => ref.read(inbox).page(page: page, size: PagedListController.pageSize);

  @override
  Object idOf(InboxNotification<T> item) => item.id;

  Future<void> markAllRead() async {
    final link = ref.keepAlive();
    try {
      await ref.read(inbox).markAllRead();
      ref.invalidate(unreadCount);
    } on ApiException {
      return;
    } finally {
      link.close();
    }
  }

  Future<void> clear() async {
    final link = ref.keepAlive();
    try {
      await ref.read(inbox).clear();
      state = AsyncData(PagedList.none());
      ref.invalidate(unreadCount);
    } finally {
      link.close();
    }
  }
}
