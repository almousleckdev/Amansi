import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/external_actions_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/invitation_dto.dart';
import 'invitation_card_capture.dart';

Future<void> shareInvitation(BuildContext context, WidgetRef ref, GlobalKey cardKey, InvitationDto invitation) async {
  final l10n = AppLocalizations.of(context);
  final actions = ref.read(externalActionsProvider);
  final text = l10n.inviteShareText(invitation.link);
  final bytes = await captureInvitationCard(cardKey);
  if (bytes == null) {
    await actions.share(text);
    return;
  }
  await actions.shareImage(bytes: bytes, fileName: l10n.inviteShareFileName, text: text);
}
