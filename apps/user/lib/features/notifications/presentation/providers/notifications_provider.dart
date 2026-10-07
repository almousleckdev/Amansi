import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/notification_page_dto.dart';

final notificationsProvider = FutureProvider.autoDispose<NotificationPageDto>((ref) {
  return ref.watch(notificationsRepositoryProvider).page();
});
