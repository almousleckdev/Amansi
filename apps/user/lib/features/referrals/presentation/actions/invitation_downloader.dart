import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/external_actions_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'invitation_card_capture.dart';

Future<void> downloadInvitation(BuildContext context, WidgetRef ref, GlobalKey cardKey) async {
  final l10n = AppLocalizations.of(context);
  final actions = ref.read(externalActionsProvider);
  final bytes = await captureInvitationCard(cardKey);
  final saved = bytes != null && await actions.saveImage(bytes: bytes, fileName: l10n.inviteShareFileName);
  if (!context.mounted) return;
  showAmansiMessage(
    context,
    saved ? l10n.inviteDownloadDone : l10n.inviteDownloadFailed,
    tone: saved ? AmansiMessageTone.success : AmansiMessageTone.error,
  );
}
