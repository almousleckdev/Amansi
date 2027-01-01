import 'package:amansi_network/amansi_network.dart';

import 'inbox_notification.dart';

class InboxPage<T> extends ApiPage<InboxNotification<T>> {
  const InboxPage({required super.items, required super.page, required super.size, required super.total});

  InboxPage.fromJson(Map<String, dynamic> json, T? Function(String value) parseType)
    : super.fromJson(json, (item) => InboxNotification.fromJson(item, parseType));
}
