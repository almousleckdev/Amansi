import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_order_progress/amansi_order_progress.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../chat/customer_chat_overrides.dart';
import '../config/env_config.dart';
import '../providers/env_config_provider.dart';
import '../providers/locale_provider.dart';
import 'customer_call_overrides.dart';

@pragma('vm:entry-point')
Future<void> receiveCustomerMessageInBackground(RemoteMessage message) async {
  final progress = OrderProgressCard.ofPush(message.data);
  if (progress != null) return NativeOrderProgressDisplay().show(progress);
  final call = CallPush.of(message.data);
  if (call != null) {
    final container = _container();
    final locale = await container.read(localeProvider.future);
    container.dispose();
    await call.showInBackground(language: locale?.languageCode ?? 'fr', onEvent: answerCustomerCallInBackground);
  }
}

@pragma('vm:entry-point')
Future<void> answerCustomerCallInBackground(CallEvent event) async {
  final container = _container();
  try {
    await rejectCallInBackground(event, () => container.read(callApiProvider));
  } finally {
    container.dispose();
  }
}

ProviderContainer _container() => ProviderContainer(
  overrides: [
    envConfigProvider.overrideWithValue(EnvConfig.fromDartDefines()),
    ...customerChatOverrides(),
    ...customerCallOverrides(),
  ],
);
