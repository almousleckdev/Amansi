import 'inbox_notification.dart';

class InboxPage<T> {
  const InboxPage({required this.items, required this.page, required this.size, required this.total});

  factory InboxPage.fromJson(Map<String, dynamic> json, T? Function(String value) parseType) => InboxPage(
    items: [
      for (final item in json['items'] as List) InboxNotification.fromJson(item as Map<String, dynamic>, parseType),
    ],
    page: (json['page'] as num).toInt(),
    size: (json['size'] as num).toInt(),
    total: (json['total'] as num).toInt(),
  );

  final List<InboxNotification<T>> items;
  final int page;
  final int size;
  final int total;

  bool get hasMore => (page + 1) * size < total;
}
