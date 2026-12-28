import 'package:flutter/foundation.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';

import 'full_screen_call_access.dart';

class DeviceFullScreenCallAccess implements FullScreenCallAccess {
  @override
  Future<bool> isMissing() async =>
      defaultTargetPlatform == TargetPlatform.android && !await FlutterCallkitIncoming.canUseFullScreenIntent();

  @override
  Future<void> request() => FlutterCallkitIncoming.requestFullIntentPermission();
}
