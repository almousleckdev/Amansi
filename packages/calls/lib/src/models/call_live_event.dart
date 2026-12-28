import 'dart:convert';

import 'call_status.dart';

class CallLiveEvent {
  const CallLiveEvent({required this.callId, required this.status});

  static CallLiveEvent? parse(String frame) {
    try {
      final json = jsonDecode(frame);
      if (json is! Map || json['type'] != 'CALL_CHANGED') return null;
      final callId = json['callId'];
      return callId is String ? CallLiveEvent(callId: callId, status: CallStatus.parse('${json['status']}')) : null;
    } on FormatException {
      return null;
    }
  }

  final String callId;
  final CallStatus status;
}
