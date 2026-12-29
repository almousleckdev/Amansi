import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';

Future<void> openRestaurantChat(BuildContext context, WidgetRef ref, {required String businessId}) async {
  if (!await requireSignIn(context, ref)) return;
  if (!context.mounted) return;
  final failure = await ChatNavigation.openRestaurant(context, ref, businessId: businessId);
  if (failure == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  showAmansiMessage(
    context,
    failure.code == ChatApiException.noOrderCode ? l10n.chatNoOrderMessage : l10n.chatUnavailableMessage,
    tone: AmansiMessageTone.error,
  );
}
