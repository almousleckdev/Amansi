import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/env_config_provider.dart';
import '../../../../core/providers/external_actions_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';

class TroubleSheet extends ConsumerWidget {
  const TroubleSheet({super.key, this.onUseCode});

  final VoidCallback? onUseCode;

  Future<void> _open(BuildContext context, WidgetRef ref, Uri uri) async {
    final opened = await ref.read(externalActionsProvider).openLink(uri);
    if (!opened && context.mounted) {
      showAmansiMessage(context, AppLocalizations.of(context).linkOpenFailedMessage, tone: AmansiMessageTone.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final env = ref.watch(envConfigProvider);
    final whatsapp = Uri.https('wa.me', '/${env.supportPhone.replaceAll(RegExp(r'\D'), '')}');
    return AmansiHelpSheet(
      title: l10n.troubleTitle,
      tips: [l10n.troubleTipCode, l10n.troubleTipWait, if (onUseCode != null) l10n.troubleTipPassword],
      shortcut: onUseCode == null
          ? null
          : AmansiHelpAction(
              label: l10n.sendCodeButton,
              onPressed: () {
                Navigator.of(context).pop();
                onUseCode!();
              },
            ),
      contactTitle: l10n.troubleContactTitle,
      contacts: [
        AmansiHelpAction(
          label: l10n.callSupportAction,
          onPressed: () => ref.read(externalActionsProvider).call(env.supportPhone),
        ),
        AmansiHelpAction(label: l10n.whatsappSupportAction, onPressed: () => _open(context, ref, whatsapp)),
        AmansiHelpAction(
          label: l10n.emailSupportAction,
          onPressed: () => _open(context, ref, Uri(scheme: 'mailto', path: env.supportEmail)),
        ),
      ],
    );
  }
}
