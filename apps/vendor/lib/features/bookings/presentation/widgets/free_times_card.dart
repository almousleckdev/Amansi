import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../guest_booking_draft.dart';

class FreeTimesCard extends ConsumerWidget {
  const FreeTimesCard({super.key, required this.draft, required this.times});

  final GuestBookingDraft draft;
  final AutoDisposeFutureProvider<List<SlotDto>> times;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      title: l10n.bookingHourLabel,
      child: ref
          .watch(times)
          .when(
            loading: () => const ShimmerLine(width: 220),
            error: (error, _) => ApiErrorRetry(error: error, onRetry: () => ref.invalidate(times)),
            data: (slots) => slots.isEmpty
                ? MutedNote(l10n.noBookingHours)
                : BookingTimeSlotGrid(
                    slots: slots,
                    selectedStart: draft.startsAt,
                    onChoose: (slot) => draft.chooseTime(slot.startsAt),
                  ),
          ),
    );
  }
}
