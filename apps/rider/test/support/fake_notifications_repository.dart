import 'package:rider_app/features/notifications/data/notification_page_dto.dart';
import 'package:rider_app/features/notifications/data/notification_type.dart';
import 'package:rider_app/features/notifications/data/notifications_repository.dart';

import 'dispatch_json.dart';

class FakeNotificationsRepository implements NotificationsRepository {
  final List<NotificationPageDto> pages = [
    NotificationPageDto.fromJson(notificationPageJson([]), NotificationType.tryParse),
  ];
  Duration markLatency = Duration.zero;
  Exception? markError;
  int unread = 0;
  final List<String> calls = [];

  @override
  Future<NotificationPageDto> page({int page = 0, int size = 20}) async {
    calls.add('page:$page');
    return pages[page.clamp(0, pages.length - 1)];
  }

  @override
  Future<int> unreadCount() async {
    calls.add('unreadCount');
    return unread;
  }

  @override
  Future<void> markRead(String notificationId) async {
    calls.add('markRead:$notificationId');
    unread--;
  }

  @override
  Future<void> markAllRead() async {
    calls.add('markAllRead');
    if (markLatency > Duration.zero) await Future<void>.delayed(markLatency);
    if (markError != null) throw markError!;
    unread = 0;
  }

  @override
  Future<void> clear() async {
    calls.add('clear');
    pages
      ..clear()
      ..add(NotificationPageDto.fromJson(notificationPageJson([]), NotificationType.tryParse));
    unread = 0;
  }
}
