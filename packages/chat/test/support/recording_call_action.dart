import 'package:amansi_chat/amansi_chat.dart';
import 'package:flutter/widgets.dart';

class RecordingCallAction implements ChatCallAction {
  final List<String> called = [];

  @override
  Future<void> start(BuildContext context, ChatConversation conversation) async => called.add(conversation.id);
}
