import 'package:amansi_chat/amansi_chat.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tell_chat_unavailable.dart';

Future<void> openSupportChat(BuildContext context, WidgetRef ref) async {
  final failure = await ChatNavigation.openSupport(context, ref);
  if (failure != null && context.mounted) tellChatUnavailable(context);
}
