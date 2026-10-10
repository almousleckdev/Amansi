import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/external_actions_provider.dart';
import '../../../../core/push/push_gateway_provider.dart';
import '../../../../core/push/push_permission_provider.dart';
import '../../../../core/push/push_preference.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends ConsumerState<NotificationSettingsScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.invalidate(pushPermissionProvider);
  }

  Future<void> _toggle(bool enabled) async {
    await ref.read(pushPreferenceProvider.notifier).setEnabled(enabled);
    if (enabled) await ref.read(pushGatewayProvider).requestPermission();
    ref.invalidate(pushPermissionProvider);
  }

  String _statusLabel(AppLocalizations l10n, PushPermissionStatus status) => switch (status) {
    PushPermissionStatus.granted => l10n.pushStatusAllowed,
    PushPermissionStatus.denied => l10n.pushStatusBlocked,
    PushPermissionStatus.notDetermined => l10n.pushStatusNotAsked,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final enabled = ref.watch(pushPreferenceProvider).valueOrNull ?? true;
    final status = ref.watch(pushPermissionProvider).valueOrNull;
    final blocked = status == PushPermissionStatus.denied;
    return RiderPage(
      title: l10n.notificationSettingsTitle,
      showBack: true,
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.pushToggleTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(l10n.pushToggleSubtitle, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13)),
                  ],
                ),
              ),
              AmansiSwitch(value: enabled, onChanged: _toggle),
            ],
          ),
          const AmansiDivider(spacing: AmansiSpacing.m),
          if (status != null) Text(_statusLabel(l10n, status), style: const TextStyle(fontWeight: FontWeight.w500)),
          if (!enabled) ...[
            const SizedBox(height: AmansiSpacing.m),
            Text(l10n.pushOffWarning, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13, height: 1.4)),
          ],
          if (blocked) ...[
            const SizedBox(height: AmansiSpacing.m),
            Text(
              l10n.pushBlockedHint,
              style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiButton(
              label: l10n.openPhoneSettingsAction,
              onPressed: () => ref.read(externalActionsProvider).openAppSettings(),
            ),
          ],
        ],
      ),
    );
  }
}
