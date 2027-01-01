import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/save_picture.dart';
import '../../../../l10n/generated/app_localizations.dart';

Future<void> downloadInvitation(BuildContext context, WidgetRef ref, GlobalKey cardKey) {
  final l10n = AppLocalizations.of(context);
  return savePicture(
    context,
    ref,
    of: cardKey,
    fileName: l10n.inviteShareFileName,
    savedMessage: l10n.inviteDownloadDone,
    failedMessage: l10n.inviteDownloadFailed,
  );
}
