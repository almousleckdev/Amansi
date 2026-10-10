import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/env_config_provider.dart';
import '../../../../core/providers/external_actions_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';

class TroubleSheet extends ConsumerWidget {
  const TroubleSheet({super.key, this.onUseCode});

  final VoidCallback? onUseCode;

  Widget _tip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7, right: AmansiSpacing.s),
            child: SizedBox(
              width: 5,
              height: 5,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AmansiColors.primary, shape: BoxShape.circle),
              ),
            ),
          ),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4))),
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref, Uri uri) async {
    final opened = await ref.read(externalActionsProvider).openLink(uri);
    if (!opened && context.mounted) showAmansiMessage(context, AppLocalizations.of(context).linkOpenFailedMessage);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final env = ref.watch(envConfigProvider);
    final whatsapp = Uri.https('wa.me', '/${env.supportPhone.replaceAll(RegExp(r'\D'), '')}');
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AmansiSpacing.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.troubleTitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          const SizedBox(height: AmansiSpacing.m),
          _tip(l10n.troubleTipCode),
          _tip(l10n.troubleTipWait),
          if (onUseCode != null) ...[
            _tip(l10n.troubleTipPassword),
            const SizedBox(height: AmansiSpacing.xs),
            AmansiButton(
              label: l10n.sendCodeButton,
              secondary: true,
              onPressed: () {
                Navigator.of(context).pop();
                onUseCode!();
              },
            ),
          ],
          const SizedBox(height: AmansiSpacing.m),
          Text(l10n.troubleContactTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: AmansiSpacing.s),
          AmansiButton(
            label: l10n.callSupportAction,
            onPressed: () => ref.read(externalActionsProvider).call(env.supportPhone),
          ),
          const SizedBox(height: AmansiSpacing.s),
          AmansiButton(
            label: l10n.whatsappSupportAction,
            secondary: true,
            onPressed: () => _open(context, ref, whatsapp),
          ),
          const SizedBox(height: AmansiSpacing.s),
          AmansiButton(
            label: l10n.emailSupportAction,
            secondary: true,
            onPressed: () => _open(context, ref, Uri(scheme: 'mailto', path: env.supportEmail)),
          ),
        ],
      ),
    );
  }
}
