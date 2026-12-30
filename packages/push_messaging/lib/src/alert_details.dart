import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'push_tap.dart';
import 'ring_style.dart';

class AlertDetails {
  const AlertDetails._();

  static const smallIcon = '@drawable/ic_stat_notification';
  static const alertChannelId = 'amansi_alerts';
  static const _alertChannelName = 'Alerts';
  static const _repeatSoundUntilAnswered = 4;

  static NotificationDetails of(PushTap alert) =>
      alert.rings ? _ringing(alert.ringFor, RingStyle.of(alert.type)) : _standard;

  static const _standard = NotificationDetails(
    android: AndroidNotificationDetails(
      alertChannelId,
      _alertChannelName,
      importance: Importance.high,
      priority: Priority.high,
      icon: smallIcon,
    ),
    iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
  );

  static NotificationDetails _ringing(Duration ringFor, RingStyle style) => NotificationDetails(
    android: AndroidNotificationDetails(
      style.channelId,
      style.channelName,
      importance: Importance.max,
      priority: Priority.max,
      icon: smallIcon,
      category: AndroidNotificationCategory.call,
      visibility: NotificationVisibility.public,
      sound: RawResourceAndroidNotificationSound(style.androidSound),
      audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 700, 400, 700, 600]),
      additionalFlags: style.insists ? Int32List.fromList([_repeatSoundUntilAnswered]) : null,
      ongoing: style.insists,
      autoCancel: !style.insists,
      timeoutAfter: ringFor.inMilliseconds,
    ),
    iOS: const DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      sound: RingStyle.iosSound,
      interruptionLevel: InterruptionLevel.timeSensitive,
    ),
  );
}
