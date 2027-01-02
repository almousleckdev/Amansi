import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/booking_draft.dart';
import '../../data/table_watch.dart';
import 'booking_actions.dart';
import 'watch_table_actions.dart';

class TableWatchCard extends ConsumerWidget {
  const TableWatchCard({super.key, required this.watch});

  final TableWatch watch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final strings = BookingStrings.of(context);
    final openingAt = watch.openingAt;
    return AmansiSectionCard(
      title: watch.businessName,
      subtitle: '${strings.wholeDay(watch.day)}, ${strings.guests(watch.partySize)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AmansiSpacing.m,
        children: [
          Text(toBeginningOfSentenceCase(l10n.watchTableHours(watch.from, watch.until))),
          if (openingAt != null) ...[
            AmansiNote(
              icon: AmansiIcons.notifications,
              color: AmansiColors.success,
              message: l10n.watchTableOpen(formatOperatingTime(openingAt)),
            ),
            AmansiButton(
              label: l10n.watchTableBook(formatOperatingTime(openingAt)),
              pill: true,
              onPressed: () => BookingActions(
                context,
                ref,
                locationId: watch.locationId,
              ).openPrefilled((_) => BookingDraft.at(openingAt, watch.partySize)),
            ),
          ],
          AmansiTextButton(
            label: l10n.watchTableStop,
            color: AmansiColors.danger,
            onPressed: () => WatchTableActions(context, ref).stop(watch),
          ),
        ],
      ),
    );
  }
}
