import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'alert_details.dart';
import 'alert_payload.dart';
import 'alert_presenter.dart';
import 'push_tap.dart';

class LocalAlertPresenter implements AlertPresenter {
  LocalAlertPresenter({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _ringingId = 1;

  final FlutterLocalNotificationsPlugin _plugin;
  final StreamController<PushTap> _taps = StreamController<PushTap>.broadcast();
  Future<void>? _ready;

  @override
  Stream<PushTap> get taps {
    if (defaultTargetPlatform == TargetPlatform.android) unawaited(_initialize());
    return _taps.stream;
  }

  Future<void> _initialize() {
    return _ready ??= _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(AlertDetails.smallIcon),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final tap = AlertPayload.decode(response.payload);
        if (tap != null) _taps.add(tap);
      },
    );
  }

  @override
  Future<void> show(PushTap alert) async {
    final title = alert.title;
    if (title == null) return;
    await _initialize();
    await _plugin.show(
      id: _idOf(alert),
      title: title,
      body: alert.body,
      notificationDetails: AlertDetails.of(alert),
      payload: AlertPayload.encode(alert),
    );
  }

  @override
  Future<void> stopRinging() async {
    await _initialize();
    await _plugin.cancel(id: _ringingId);
  }

  @override
  Future<void> clearAlerts() async {
    await _initialize();
    if (defaultTargetPlatform == TargetPlatform.iOS) return _plugin.cancelAll();
    for (final alert in await _plugin.getActiveNotifications()) {
      final id = alert.id;
      if (id != null && alert.channelId == AlertDetails.alertChannelId) await _plugin.cancel(id: id, tag: alert.tag);
    }
  }

  static int _idOf(PushTap alert) =>
      alert.rings ? _ringingId : (alert.conversationId ?? alert.notificationId ?? alert.type).hashCode & 0x7fffffff;
}
