import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/report_failed_opening.dart';
import '../../../../core/providers/external_actions_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/data/storefront_location_dto.dart';
import '../../../restaurant/presentation/providers/restaurant_menu_provider.dart';
import 'booking_actions.dart';

class MyBookingCard extends ConsumerWidget {
  const MyBookingCard({super.key, required this.booking, required this.now});

  final BookingDto booking;
  final DateTime now;

  Widget _heading(BookingStrings strings) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        booking.businessDisplayName,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
      ),
      Text(booking.locationName, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
      const SizedBox(height: AmansiSpacing.s),
      BookingStatusPill(booking: booking),
    ],
  );

  List<BookingFact> _facts(AppLocalizations l10n, BookingStrings strings) => [
    BookingFact(
      label: strings.dayLabel,
      value: strings.dayOf(booking.startsAt),
      detail: strings.monthOf(booking.startsAt),
    ),
    BookingFact(
      label: strings.hourLabel,
      value: formatOperatingTime(booking.startsAt),
      detail: switch (booking.endsAt) {
        final endsAt? => strings.until(formatOperatingTime(endsAt)),
        null => null,
      },
    ),
    if (booking.tables.isNotEmpty)
      BookingFact(
        label: strings.tableLabel,
        value: booking.tables.numbers.join(', '),
        detail: booking.tables.areas.isEmpty ? null : booking.tables.areas,
      ),
  ];

  Widget _contact(BuildContext context, WidgetRef ref, AppLocalizations l10n, StorefrontLocationDto? place) => Row(
    spacing: AmansiSpacing.s,
    children: [
      Expanded(
        child: AmansiButton(
          label: l10n.bookingMessageAction,
          secondary: true,
          pill: true,
          onPressed: () => BookingActions(context, ref, locationId: booking.locationId).openChat(booking),
        ),
      ),
      Expanded(
        child: AmansiButton(
          label: l10n.infoDirectionsAction,
          secondary: true,
          pill: true,
          onPressed: place == null
              ? null
              : () => reportFailedOpening(
                  context,
                  ref
                      .read(externalActionsProvider)
                      .openDirections(MapDestination(latitude: place.latitude, longitude: place.longitude)),
                ),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final strings = BookingStrings.of(context);
    final place = ref.watch(restaurantMenuProvider(booking.locationId)).valueOrNull?.location;
    const gap = SizedBox(height: AmansiSpacing.m);
    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heading(strings),
          gap,
          BookingFactTiles(facts: _facts(l10n, strings)),
          gap,
          Text(
            '${strings.guests(booking.partySize)}, ${strings.purpose(booking)}',
            style: const TextStyle(fontSize: 14, color: AmansiColors.textPrimary),
          ),
          if (booking.reason case final reason?)
            Text(strings.reason(reason), style: const TextStyle(fontSize: 13, color: AmansiColors.danger)),
          if (booking.confirmedByCustomer && booking.isOpenAt(now))
            Text(l10n.bookingComingConfirmed, style: const TextStyle(fontSize: 13, color: AmansiColors.success)),
          if (booking.isComingAt(now)) ...[gap, _contact(context, ref, l10n, place)],
          if (booking.canBeConfirmedAt(now)) ...[
            const SizedBox(height: AmansiSpacing.s),
            AmansiButton(
              label: l10n.bookingComingAction,
              pill: true,
              backgroundColor: AmansiColors.accent,
              foregroundColor: AmansiColors.textPrimary,
              onPressed: () => BookingActions(context, ref, locationId: booking.locationId).confirm(booking),
            ),
          ],
        ],
      ),
    );
  }
}
