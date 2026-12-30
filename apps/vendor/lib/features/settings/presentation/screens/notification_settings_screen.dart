import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/device_place_providers.dart';
import '../../../../core/push/push_preference.dart';
import '../../../../l10n/generated/app_localizations.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.notificationSettingsTitle),
      body: PushSettingsView(
        preference: pushPreferenceProvider,
        subtitle: l10n.pushToggleSubtitle,
        blockedHint: l10n.pushBlockedHint,
        offWarning: l10n.pushOffWarning,
        onOpenPhoneSettings: ref.read(deviceLocationProvider).openAppSettings,
      ),
    );
  }
}
