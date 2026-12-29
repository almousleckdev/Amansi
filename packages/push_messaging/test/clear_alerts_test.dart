import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('on Android only the read alerts are removed, never a ringing offer', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final cancelled = <Object?>[];
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (call) async {
        if (call.method == 'initialize') return true;
        if (call.method == 'getActiveNotifications') {
          return [
            {'id': 0, 'channelId': 'amansi_alerts', 'tag': 'FCM-1'},
            {'id': 7, 'channelId': 'amansi_alerts', 'tag': null},
            {'id': 1, 'channelId': 'amansi_offers', 'tag': null},
          ];
        }
        if (call.method == 'cancel') cancelled.add((call.arguments as Map)['id']);
        return null;
      },
    );

    await LocalAlertPresenter().clearAlerts();

    expect(cancelled, [0, 7]);
  });
}
