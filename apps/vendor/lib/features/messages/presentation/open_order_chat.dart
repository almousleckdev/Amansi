import 'package:amansi_chat/amansi_chat.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tell_chat_unavailable.dart';

Future<void> openOrderChat(
  BuildContext context,
  WidgetRef ref, {
  required String orderId,
  required ChatRole counterpart,
}) async {
  final failure = await ChatNavigation.openOrderChat(context, ref, orderId: orderId, counterpart: counterpart);
  if (failure != null && context.mounted) tellChatUnavailable(context);
}
