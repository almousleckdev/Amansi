import 'package:flutter_callkit_incoming/entities/entities.dart';

import '../data/call_api.dart';
import '../models/call_api_exception.dart';
import '../state/call_attempts.dart';
import 'android_call_phone.dart';
import 'call_phone_event_type.dart';

Future<void> rejectCallInBackground(CallEvent button, CallApi Function() api) async {
  final event = AndroidCallPhone.callPhoneEventOf(button);
  if (event?.type != CallPhoneEventType.declined) return;
  try {
    await callAttempts(() => api().reject(event!.callId), until: () => false);
  } on CallApiException {
    return;
  }
}
