import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/notification_switch.dart';
import 'notification_switch_controller.dart';

final notificationSwitchProvider = AsyncNotifierProvider.autoDispose
    .family<NotificationSwitchController, bool, NotificationSwitch>(NotificationSwitchController.new);
