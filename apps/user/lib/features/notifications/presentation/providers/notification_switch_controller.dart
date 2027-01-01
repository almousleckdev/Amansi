import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/notification_switch.dart';

class NotificationSwitchController extends AutoDisposeFamilyAsyncNotifier<bool, NotificationSwitch> {
  @override
  Future<bool> build(NotificationSwitch arg) => ref.watch(notificationSwitchRepositoryProvider).isOn(arg);

  Future<void> change({required bool enabled}) async {
    final previous = state;
    state = AsyncData(enabled);
    try {
      state = AsyncData(await ref.read(notificationSwitchRepositoryProvider).change(arg, enabled: enabled));
    } catch (_) {
      state = previous;
      rethrow;
    }
  }
}
