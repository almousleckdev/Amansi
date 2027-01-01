import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/notification_switch.dart';
import '../providers/notification_switch_provider.dart';

class NotificationSwitchCard extends ConsumerWidget {
  const NotificationSwitchCard({super.key, required this.which});

  final NotificationSwitch which;

  Future<void> _change(BuildContext context, WidgetRef ref, bool enabled) async {
    try {
      await ref.read(notificationSwitchProvider(which).notifier).change(enabled: enabled);
    } on ApiException catch (error) {
      if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final enabled = ref.watch(notificationSwitchProvider(which)).valueOrNull;
    if (enabled == null) return const SizedBox.shrink();
    final (title, subtitle) = switch (which) {
      NotificationSwitch.bookingReminders => (l10n.bookingRemindersTitle, l10n.bookingRemindersSubtitle),
      NotificationSwitch.restaurantNews => (l10n.restaurantNewsTitle, l10n.restaurantNewsSubtitle),
    };
    return Padding(
      padding: const EdgeInsets.only(top: AmansiSpacing.m),
      child: AmansiSectionCard(
        child: AmansiSwitchRow(
          title: title,
          subtitle: subtitle,
          value: enabled,
          onChanged: (wanted) => _change(context, ref, wanted),
        ),
      ),
    );
  }
}
