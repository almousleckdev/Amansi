import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/share_picture.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/invitation_dto.dart';

Future<void> shareInvitation(BuildContext context, WidgetRef ref, GlobalKey cardKey, InvitationDto invitation) {
  final l10n = AppLocalizations.of(context);
  return sharePicture(
    ref,
    of: cardKey,
    fileName: l10n.inviteShareFileName,
    text: l10n.inviteShareText(invitation.link),
  );
}
