import '../inbox/inbox_notification.dart';
import '../inbox/inbox_page.dart';
import '../inbox/notification_inbox.dart';

class FakeNotificationInbox<T> implements NotificationInbox<T> {
  List<InboxNotification<T>> items = [];
  int unread = 0;
  Exception? failure;
  final List<String> calls = [];

  void _answer(String call) {
    calls.add(call);
    if (failure case final failure?) throw failure;
  }

  @override
  Future<InboxPage<T>> page({int page = 0, int size = 20}) async {
    _answer('page:$page');
    return InboxPage(items: items.skip(page * size).take(size).toList(), page: page, size: size, total: items.length);
  }

  @override
  Future<int> unreadCount() async {
    _answer('unreadCount');
    return unread;
  }

  @override
  Future<void> markRead(String notificationId) async {
    _answer('markRead:$notificationId');
    unread--;
  }

  @override
  Future<void> markAllRead() async {
    _answer('markAllRead');
    unread = 0;
  }

  @override
  Future<void> clear() async {
    _answer('clear');
    items = [];
    unread = 0;
  }
}
