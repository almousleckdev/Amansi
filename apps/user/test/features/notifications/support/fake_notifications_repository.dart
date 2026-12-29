import 'package:user_app/features/notifications/data/notification_dto.dart';
import 'package:user_app/features/notifications/data/notification_page_dto.dart';
import 'package:user_app/features/notifications/data/notification_type.dart';
import 'package:user_app/features/notifications/data/notifications_repository.dart';

NotificationDto buildNotification({
  String id = 'n-1',
  NotificationType? type = NotificationType.orderAccepted,
  Map<String, String> params = const {'orderReference': 'AMS-1', 'businessName': 'Chez Awa'},
  bool read = false,
  DateTime? createdAt,
}) => NotificationDto(id: id, type: type, params: params, createdAt: createdAt ?? DateTime.now(), read: read);

class FakeNotificationsRepository implements NotificationsRepository {
  List<NotificationDto> items = [buildNotification()];
  Duration markLatency = Duration.zero;
  Exception? markError;
  int unread = 1;
  int clearCalls = 0;
  Exception? clearError;
  int markAllReadCalls = 0;
  final markedRead = <String>[];
  int unreadCountCalls = 0;
  Exception? error;

  @override
  Future<NotificationPageDto> page({int page = 0, int size = 20}) async {
    if (error != null) throw error!;
    return NotificationPageDto(items: items, page: 0, size: size, total: items.length);
  }

  @override
  Future<void> clear() async {
    clearCalls++;
    if (clearError != null) throw clearError!;
    items = [];
    unread = 0;
  }

  @override
  Future<int> unreadCount() async {
    unreadCountCalls++;
    return unread;
  }

  @override
  Future<void> markRead(String notificationId) async {
    markedRead.add(notificationId);
    unread--;
  }

  @override
  Future<void> markAllRead() async {
    markAllReadCalls++;
    if (markLatency > Duration.zero) await Future<void>.delayed(markLatency);
    if (markError != null) throw markError!;
    unread = 0;
  }
}
