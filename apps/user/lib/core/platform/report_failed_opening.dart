import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';

Future<void> reportFailedOpening(BuildContext context, Future<bool> opening) async {
  final opened = await opening;
  if (!opened && context.mounted) {
    showAmansiMessage(context, AppLocalizations.of(context).couldNotOpenMessage, tone: AmansiMessageTone.error);
  }
}
