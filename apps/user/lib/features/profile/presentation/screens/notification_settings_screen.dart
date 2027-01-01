import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/external_actions_provider.dart';
import '../../../../core/push/push_preference.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../notifications/data/notification_switch.dart';
import '../../../notifications/presentation/widgets/notification_switch_card.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.notificationSettingsTitle),
      body: PushSettingsView(
        preference: pushPreferenceProvider,
        subtitle: l10n.pushToggleSubtitle,
        blockedHint: l10n.pushBlockedHint,
        onOpenPhoneSettings: ref.read(externalActionsProvider).openAppSettings,
        more: [
          if (ref.watch(isSignedInProvider))
            for (final which in NotificationSwitch.values) NotificationSwitchCard(which: which),
        ],
      ),
    );
  }
}
