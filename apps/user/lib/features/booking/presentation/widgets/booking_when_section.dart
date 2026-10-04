import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/time/operating_time.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/booking_draft.dart';
import '../../data/booking_dtos.dart';
import '../providers/booking_providers.dart';
import 'booking_field_tag.dart';

class BookingWhenSection extends ConsumerWidget {
  const BookingWhenSection({
    super.key,
    required this.locationId,
    required this.draft,
    required this.onPickDate,
    required this.onChooseSlot,
    this.excludingBookingId,
  });

  final String locationId;
  final BookingDraft draft;
  final String? excludingBookingId;
  final VoidCallback onPickDate;
  final ValueChanged<SlotDto> onChooseSlot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final day = draft.date;
    return AmansiSectionCard(
      title: l10n.bookingWhenTitle,
      trailing: const BookingFieldTag(isRequired: true),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AmansiDetailRow(
            icon: AmansiIcons.calendar,
            label: l10n.bookingDateLabel,
            value: day == null ? l10n.bookingChooseDate : DateFormat.yMMMMEEEEd(localeName).format(day),
            valueColor: day == null ? AmansiColors.textMuted : AmansiColors.textPrimary,
            onTap: onPickDate,
            trailing: const AmansiIcon(AmansiIcons.chevronRight, color: AmansiColors.textMuted),
          ),
          const AmansiDivider(),
          const SizedBox(height: AmansiSpacing.s),
          Text(l10n.bookingTimeLabel, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12)),
          const SizedBox(height: AmansiSpacing.s),
          _slots(context, ref, l10n, day),
        ],
      ),
    );
  }

  Widget _slots(BuildContext context, WidgetRef ref, AppLocalizations l10n, DateTime? day) {
    if (day == null) {
      return Text(l10n.bookingPickDateFirst, style: const TextStyle(color: AmansiColors.textMuted));
    }
    final query = (
      locationId: locationId,
      day: day,
      partySize: draft.partySize,
      excludingBookingId: excludingBookingId,
    );
    return ref.watch(bookingSlotsProvider(query)).when(
          loading: () => const ShimmerLine(width: 220),
          error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(bookingSlotsProvider(query))),
          data: (slots) => slots.isEmpty
              ? Text(l10n.bookingNoSlotsMessage, style: const TextStyle(color: AmansiColors.textMuted))
              : Wrap(
                  spacing: AmansiSpacing.s,
                  runSpacing: AmansiSpacing.s,
                  children: [
                    for (final slot in slots)
                      AmansiChip(
                        label: formatOperatingTime(slot.startsAt),
                        selected: draft.slot?.startsAt == slot.startsAt,
                        onPressed: slot.available ? () => onChooseSlot(slot) : null,
                      ),
                  ],
                ),
        );
  }
}
