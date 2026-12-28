import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/external_actions_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/support_contacts_provider.dart';

class EmergencyScreen extends ConsumerWidget {
  const EmergencyScreen({super.key});

  static const _shieldSize = 72.0;

  Future<void> _call(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final phone = (await ref.read(supportContactsProvider.future)).emergencyPhone;
    if (phone == null) {
      if (context.mounted) showAmansiMessage(context, l10n.emergencyUnavailable, tone: AmansiMessageTone.warning);
      return;
    }
    final opened = await ref.read(externalActionsProvider).call(phone);
    if (!opened && context.mounted) showAmansiMessage(context, l10n.callFailed, tone: AmansiMessageTone.error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AmansiColors.primary,
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.all(AmansiSpacing.xs),
                  child: AmansiBackButton(iconColor: AmansiColors.surface),
                ),
              ),
              const Spacer(),
              Container(
                width: _shieldSize,
                height: _shieldSize,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: AmansiColors.surface),
                child: const AmansiIcon(AmansiIcons.shield, size: 40, color: AmansiColors.primary),
              ),
              const SizedBox(height: AmansiSpacing.m),
              Text(
                l10n.emergencyTitle,
                style: const TextStyle(color: AmansiColors.surface, fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AmansiSpacing.s),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.xl),
                child: Text(
                  l10n.emergencyMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AmansiColors.surface.withValues(alpha: 0.9), fontSize: 14, height: 1.4),
                ),
              ),
              const SizedBox(height: AmansiSpacing.l),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.l),
                child: SizedBox(
                  width: double.infinity,
                  child: AmansiButton(
                    label: l10n.callNowAction,
                    pill: true,
                    backgroundColor: AmansiColors.danger,
                    onPressed: () => _call(context, ref),
                  ),
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}
