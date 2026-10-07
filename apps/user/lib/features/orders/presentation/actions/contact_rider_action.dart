import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/external_actions_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';

enum _RiderContact { call, sms }

Future<void> contactRider(BuildContext context, WidgetRef ref, String phoneNumber) async {
  final l10n = AppLocalizations.of(context);
  final choice = await showAmansiChoiceSheet<_RiderContact>(
    context: context,
    title: l10n.trackingChatRider,
    cancelLabel: l10n.cancelAction,
    choices: [
      AmansiChoice(value: _RiderContact.call, label: l10n.trackingCallRider),
      AmansiChoice(value: _RiderContact.sms, label: l10n.trackingSmsRider),
    ],
  );
  if (choice == null || !context.mounted) return;
  final actions = ref.read(externalActionsProvider);
  final started = switch (choice) {
    _RiderContact.call => await actions.call(phoneNumber),
    _RiderContact.sms => await actions.sendSms(phoneNumber),
  };
  if (started || !context.mounted) return;
  showAmansiMessage(context, choice == _RiderContact.call ? l10n.trackingCallFailed : l10n.trackingSmsFailed);
}
