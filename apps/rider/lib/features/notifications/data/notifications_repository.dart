import 'notification_page_dto.dart';

abstract interface class NotificationsRepository {
  Future<NotificationPageDto> page({int page = 0, int size = 20});

  Future<int> unreadCount();

  Future<void> markRead(String notificationId);

  Future<void> markAllRead();
}
