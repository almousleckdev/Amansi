import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';

void explainChatFailure(BuildContext context, ChatApiException? failure) {
  if (failure == null) return;
  final l10n = AppLocalizations.of(context);
  showAmansiMessage(
    context,
    failure.code == ChatApiException.noOrderCode ? l10n.chatNoOrderMessage : l10n.chatUnavailableMessage,
    tone: AmansiMessageTone.error,
  );
}
