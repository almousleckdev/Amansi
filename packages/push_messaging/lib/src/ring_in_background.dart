import 'package:firebase_messaging/firebase_messaging.dart';

import 'local_alert_presenter.dart';
import 'push_tap.dart';

@pragma('vm:entry-point')
Future<void> ringInBackground(RemoteMessage message) async {
  if (message.notification != null) return;
  final alert = PushTap.fromData(message.data);
  if (alert.rings) await LocalAlertPresenter().show(alert);
}
