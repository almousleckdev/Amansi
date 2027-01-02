import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'alert_presenter_provider.dart';
import 'chat_message_alert.dart';
import 'push_preference_notifier.dart';

void alertIncomingMessage(
  Ref ref,
  String conversationId, {
  required AsyncNotifierProvider<PushPreferenceNotifier, bool> preference,
  required String language,
}) {
  if (!(ref.read(preference).valueOrNull ?? true)) return;
  ref.read(alertPresenterProvider).show(chatMessageAlert(conversationId: conversationId, language: language));
}
