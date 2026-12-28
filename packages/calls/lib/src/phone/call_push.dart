import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';

import '../state/call_controller.dart';
import '../strings/call_strings.dart';
import 'android_call_notice.dart';

class CallPush {
  const CallPush._({required this.callId, required this.rings, this.expiresAt});

  static CallPush? of(Map<String, dynamic> data) {
    final callId = data['callId'];
    if (callId is! String) return null;
    return switch (data['type']) {
      'INCOMING_CALL' => CallPush._(callId: callId, rings: true, expiresAt: DateTime.tryParse('${data['expiresAt']}')),
      'CALL_ENDED' => CallPush._(callId: callId, rings: false),
      _ => null,
    };
  }

  final String callId;
  final bool rings;
  final DateTime? expiresAt;

  Duration ringFor(DateTime now) {
    final left = expiresAt?.difference(now);
    return left == null || left <= Duration.zero || left > CallController.ringsAtMost
        ? CallController.ringsAtMost
        : left;
  }

  Future<void> showInBackground({required String language, required BackgroundMessageHandler onEvent}) async {
    if (!rings) return FlutterCallkitIncoming.endCall(callId);
    await FlutterCallkitIncoming.onBackgroundMessage(onEvent);
    await FlutterCallkitIncoming.showCallkitIncoming(
      androidCallNotice(callId, strings: CallStrings.forLanguage(language), ringFor: ringFor(DateTime.now())),
    );
  }
}
