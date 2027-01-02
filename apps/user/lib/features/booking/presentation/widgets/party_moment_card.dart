import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/party_draft.dart';
import '../../data/booking_terms.dart';
import '../providers/booking_providers.dart';

class PartyMomentCard extends ConsumerWidget {
  const PartyMomentCard({
    super.key,
    required this.locationId,
    required this.terms,
    required this.draft,
    required this.onChanged,
  });

  final String locationId;
  final BookingTerms terms;
  final PartyDraft draft;
  final VoidCallback onChanged;

  void _edit(VoidCallback change) {
    change();
    onChanged();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = operatingDay(ref.watch(clockProvider)());
    final query = (locationId: locationId, day: draft.day, partySize: 1, excludingBookingId: null);
    return AmansiSectionCard(
      title: l10n.partyTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SeatStepperRow(
            icon: AmansiIcons.guests,
            label: BookingStrings.of(context).guestsLabel,
            count: draft.guests,
            least: terms.largestParty + 1,
            most: terms.largestGroup,
            onChanged: (guests) => _edit(() => draft.guests = guests),
          ),
          const AmansiDivider(),
          BookingDayRow(
            today: today.add(const Duration(days: PartyDraft.soonestDays)),
            last: today.add(const Duration(days: PartyDraft.farthestDays)),
            selected: draft.day,
            onChosen: (day) => _edit(() => draft.changeDay(day)),
          ),
          const AmansiDivider(),
          ref
              .watch(bookingSlotsProvider(query))
              .when(
                loading: () => const ShimmerLine(width: 220),
                error: (error, _) =>
                    ErrorRetryView(error: error, onRetry: () => ref.invalidate(bookingSlotsProvider(query))),
                data: (hours) => hours.isEmpty
                    ? Text(l10n.bookingNoSlotsMessage, style: const TextStyle(color: AmansiColors.textMuted))
                    : BookingHourRow(
                        slots: [for (final hour in hours) hour.regardlessOfSeats],
                        selectedStart: draft.startsAt,
                        onChosen: (hour) => _edit(() => draft.startsAt = hour.startsAt),
                      ),
              ),
        ],
      ),
    );
  }
}
