import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/booking_reminders_provider.dart';

class BookingRemindersCard extends ConsumerWidget {
  const BookingRemindersCard({super.key});

  Future<void> _change(BuildContext context, WidgetRef ref, bool enabled) async {
    try {
      await ref.read(bookingRemindersProvider.notifier).change(enabled: enabled);
    } on ApiException catch (error) {
      if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final enabled = ref.watch(bookingRemindersProvider).valueOrNull;
    if (enabled == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AmansiSpacing.m),
      child: AmansiSectionCard(
        child: AmansiSwitchRow(
          title: l10n.bookingRemindersTitle,
          subtitle: l10n.bookingRemindersSubtitle,
          value: enabled,
          onChanged: (wanted) => _change(context, ref, wanted),
        ),
      ),
    );
  }
}
