import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AppIcon {
  const AppIcon._();

  static const channel = MethodChannel('amansi/app_icon');

  static Future<void> showUnread(int count) async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    try {
      await channel.invokeMethod<void>('showUnread', count);
    } on MissingPluginException {
      return;
    }
  }
}
