import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../guest_booking_draft.dart';
import '../providers/operating_today_provider.dart';
import 'seat_stepper_row.dart';

class BookingWishCard extends ConsumerWidget {
  const BookingWishCard({super.key, required this.draft, required this.mostGuests});

  static const _daysAhead = 60;

  final GuestBookingDraft draft;
  final int mostGuests;

  Future<void> _pickDay(BuildContext context, DateTime today) async {
    final first = DateTime(today.year, today.month, today.day);
    final picked = await showAmansiDatePicker(
      context: context,
      initialDate: DateTime(draft.day.year, draft.day.month, draft.day.day),
      firstDate: first,
      lastDate: DateTime(first.year, first.month, first.day + _daysAhead),
      doneLabel: AppLocalizations.of(context).doneAction,
    );
    if (picked != null && context.mounted) draft.changeDay(DateTime.utc(picked.year, picked.month, picked.day));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(operatingTodayProvider);
    return AmansiSectionCard(
      child: Column(
        children: [
          AmansiDetailRow(
            icon: AmansiIcons.calendar,
            label: l10n.bookingDayLabel,
            value: toBeginningOfSentenceCase(DateFormat.yMMMMEEEEd(l10n.localeName).format(draft.day)),
            trailing: const AmansiIcon(AmansiIcons.chevronRight, size: 20, color: AmansiColors.textMuted),
            onTap: () => _pickDay(context, today),
          ),
          const AmansiDivider(),
          SeatStepperRow(
            icon: AmansiIcons.guests,
            label: BookingStrings.of(context).guests(draft.guests),
            count: draft.guests,
            least: 1,
            most: mostGuests,
            onChanged: draft.changeGuests,
          ),
        ],
      ),
    );
  }
}
