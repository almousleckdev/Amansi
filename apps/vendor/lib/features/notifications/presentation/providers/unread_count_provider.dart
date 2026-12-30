import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';

final unreadCountProvider = FutureProvider.autoDispose<int>((ref) {
  ref.refreshEvery(const Duration(minutes: 1));
  return ref.watch(notificationsRepositoryProvider).unreadCount();
});
