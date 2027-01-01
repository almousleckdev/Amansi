import 'package:amansi_chat/amansi_chat.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../user_auth/presentation/guest/require_sign_in.dart';
import 'explain_chat_failure.dart';

Future<void> openRestaurantChat(BuildContext context, WidgetRef ref, {required String businessId}) async {
  if (!await requireSignIn(context, ref)) return;
  if (!context.mounted) return;
  final failure = await ChatNavigation.openRestaurant(context, ref, businessId: businessId);
  if (context.mounted) explainChatFailure(context, failure);
}
