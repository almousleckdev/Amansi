import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/call_api_exception.dart';
import '../state/call_api_provider.dart';
import '../state/call_attempts.dart';
import 'android_call_phone.dart';
import 'call_phone_event_type.dart';

Future<void> rejectCallInBackground(CallEvent button, ProviderContainer container) async {
  final event = AndroidCallPhone.callPhoneEventOf(button);
  try {
    if (event?.type != CallPhoneEventType.declined) return;
    await callAttempts(() => container.read(callApiProvider).reject(event!.callId), until: () => false);
  } on CallApiException {
    return;
  } finally {
    container.dispose();
  }
}
