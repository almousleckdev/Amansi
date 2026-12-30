import 'chat_alert_text.dart';
import 'push_tap.dart';

PushTap chatMessageAlert({required String conversationId, required String language}) => PushTap(
  type: 'CHAT_MESSAGE',
  conversationId: conversationId,
  title: ChatAlertText.title(language),
  body: ChatAlertText.body(language),
);
