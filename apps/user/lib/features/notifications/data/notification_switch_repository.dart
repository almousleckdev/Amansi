import 'package:amansi_network/amansi_network.dart';

import 'notification_switch.dart';

class NotificationSwitchRepository {
  const NotificationSwitchRepository(this._client);

  final ApiClient _client;

  Future<bool> isOn(NotificationSwitch which) async => _enabledIn((await _client.get(which.path)).data);

  Future<bool> change(NotificationSwitch which, {required bool enabled}) async =>
      _enabledIn((await _client.put(which.path, data: {'enabled': enabled})).data);

  static bool _enabledIn(Object? answer) => (answer! as Map<String, dynamic>)['enabled'] as bool;
}
