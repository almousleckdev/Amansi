import 'package:user_app/features/notifications/data/notification_switch.dart';
import 'package:user_app/features/notifications/data/notification_switch_repository.dart';

class FakeNotificationSwitchRepository implements NotificationSwitchRepository {
  final Set<NotificationSwitch> off = {};
  Exception? error;

  @override
  Future<bool> isOn(NotificationSwitch which) async => !off.contains(which);

  @override
  Future<bool> change(NotificationSwitch which, {required bool enabled}) async {
    if (error != null) throw error!;
    enabled ? off.remove(which) : off.add(which);
    return enabled;
  }
}
