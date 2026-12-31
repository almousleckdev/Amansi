import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_event_type.dart';
import 'chat_api_provider.dart';
import 'chat_socket_provider.dart';

class ChatUnreadController extends AutoDisposeAsyncNotifier<int> {
  static const _debounce = Duration(milliseconds: 400);

  Timer? _timer;
  bool _disposed = false;

  @override
  Future<int> build() async {
    _disposed = false;
    final socket = ref.read(chatSocketProvider);
    final subscriptions = [
      socket.events
          .where((event) => event.type == ChatEventType.message && event.message?.mine == false)
          .listen((_) => _scheduleRefresh()),
      socket.connection.where((connected) => connected).listen((_) => _scheduleRefresh()),
    ];
    final reopened = AppLifecycleListener(onResume: _scheduleRefresh);
    ref.onDispose(() {
      reopened.dispose();
      _disposed = true;
      _timer?.cancel();
      for (final subscription in subscriptions) {
        subscription.cancel();
      }
    });
    return ref.read(chatApiProvider).unreadCount();
  }

  Future<void> refresh() async {
    final fresh = await AsyncValue.guard(() => ref.read(chatApiProvider).unreadCount());
    if (!_disposed && fresh.hasValue) state = fresh;
  }

  void _scheduleRefresh() {
    _timer?.cancel();
    _timer = Timer(_debounce, () => unawaited(refresh()));
  }
}

final chatUnreadProvider = AsyncNotifierProvider.autoDispose<ChatUnreadController, int>(ChatUnreadController.new);
