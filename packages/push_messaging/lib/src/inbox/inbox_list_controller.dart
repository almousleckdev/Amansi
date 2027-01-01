import 'package:amansi_network/amansi_network.dart';

import 'inbox_notification.dart';
import 'inbox_page.dart';
import 'notification_inbox.dart';

abstract class InboxListController<T> extends PagedListController<InboxNotification<T>> {
  NotificationInbox<T> get inbox;

  void onAllRead();

  @override
  Future<InboxPage<T>> loadPage(int page) => inbox.page(page: page, size: PagedListController.pageSize);

  @override
  Object idOf(InboxNotification<T> item) => item.id;

  Future<void> markAllRead() async {
    try {
      await inbox.markAllRead();
    } on ApiException {
      return;
    }
    onAllRead();
  }
}
