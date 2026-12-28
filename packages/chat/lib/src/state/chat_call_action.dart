import 'package:flutter/widgets.dart';

import '../models/chat_conversation.dart';

abstract interface class ChatCallAction {
  Future<void> start(BuildContext context, ChatConversation conversation);
}
