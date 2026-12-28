import 'dart:async';

import 'package:amansi_chat/amansi_chat.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ui/call_problem_notice.dart';
import 'call_controller.dart';
import 'call_settings_provider.dart';

class CallStarter implements ChatCallAction {
  CallStarter(this._ref);

  final Ref _ref;

  @override
  Future<void> start(BuildContext context, ChatConversation conversation) async {
    final openSettings = _ref.read(callSettingsProvider);
    final problem = await _ref
        .read(callProvider.notifier)
        .start(
          conversationId: conversation.id,
          name: conversation.counterpart.displayName,
          avatarUrl: conversation.counterpart.avatarUrl,
        );
    if (problem == null || !context.mounted) return;
    await showCallProblem(context, problem, openSettings: openSettings);
  }
}
