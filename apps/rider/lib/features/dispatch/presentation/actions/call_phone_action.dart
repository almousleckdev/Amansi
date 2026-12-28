import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/external_actions_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';

Future<void> callPhone(BuildContext context, WidgetRef ref, String phoneNumber) async {
  final opened = await ref.read(externalActionsProvider).call(phoneNumber);
  if (!opened && context.mounted) {
    showAmansiMessage(context, AppLocalizations.of(context).callFailed, tone: AmansiMessageTone.error);
  }
}
