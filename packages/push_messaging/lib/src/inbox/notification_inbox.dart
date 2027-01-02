import 'inbox_page.dart';

abstract interface class NotificationInbox<T> {
  Future<InboxPage<T>> page({int page = 0, int size = 20});

  Future<int> unreadCount();

  Future<void> markRead(String notificationId);

  Future<void> markAllRead();

  Future<void> clear();
}
