import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../l10n/generated/app_localizations.dart';

void tellChatUnavailable(BuildContext context) =>
    showAmansiMessage(context, AppLocalizations.of(context).chatUnavailableMessage, tone: AmansiMessageTone.error);
