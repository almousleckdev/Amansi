import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'push_tap.dart';

class AlertDetails {
  const AlertDetails._();

  static const smallIcon = '@drawable/ic_stat_notification';
  static const _alertChannelId = 'amansi_alerts';
  static const _alertChannelName = 'Alerts';
  static const _ringChannelId = 'amansi_offers';
  static const _ringChannelName = 'Nouvelles livraisons';
  static const _androidRingSound = 'offer_ring';
  static const _iosRingSound = 'offer_ring.caf';
  static const _repeatSoundUntilAnswered = 4;

  static NotificationDetails of(PushTap alert) => alert.rings ? _ringing(alert.ringFor) : _standard;

  static const _standard = NotificationDetails(
    android: AndroidNotificationDetails(
      _alertChannelId,
      _alertChannelName,
      importance: Importance.high,
      priority: Priority.high,
      icon: smallIcon,
    ),
    iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
  );

  static NotificationDetails _ringing(Duration ringFor) => NotificationDetails(
    android: AndroidNotificationDetails(
      _ringChannelId,
      _ringChannelName,
      importance: Importance.max,
      priority: Priority.max,
      icon: smallIcon,
      category: AndroidNotificationCategory.call,
      visibility: NotificationVisibility.public,
      sound: const RawResourceAndroidNotificationSound(_androidRingSound),
      audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 700, 400, 700, 600]),
      additionalFlags: Int32List.fromList([_repeatSoundUntilAnswered]),
      ongoing: true,
      autoCancel: false,
      timeoutAfter: ringFor.inMilliseconds,
    ),
    iOS: const DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      sound: _iosRingSound,
      interruptionLevel: InterruptionLevel.timeSensitive,
    ),
  );
}
