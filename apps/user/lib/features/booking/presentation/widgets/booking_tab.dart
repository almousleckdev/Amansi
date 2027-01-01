import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../profile/presentation/providers/customer_profile_provider.dart';
import '../../../restaurant/data/restaurant_menu_dto.dart';
import '../providers/booking_providers.dart';
import 'booking_actions.dart';
import 'booking_card.dart';
import 'booking_hero_card.dart';

class BookingTab extends ConsumerWidget {
  const BookingTab({super.key, required this.locationId, required this.menu});

  final String locationId;
  final RestaurantMenuDto menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = BookingActions(context, ref, locationId: locationId);
    final l10n = AppLocalizations.of(context);
    if (!menu.location.acceptsBookings) {
      return Padding(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        child: Center(
          child: Text(
            BookingStrings.of(context).notTakingBookings,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AmansiColors.textMuted),
          ),
        ),
      );
    }
    final bookings = ref.watch(locationBookingsProvider(locationId));
    ref.watch(customerProfileProvider);
    final now = DateTime.now();

    return Padding(
      padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, 0, AmansiSpacing.m, AmansiSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookingHeroCard(onBook: () => actions.openForm(menu)),
          const SizedBox(height: AmansiSpacing.l),
          bookings.when(
            loading: () => const ShimmerCard(),
            error: (error, _) =>
                ErrorRetryView(error: error, onRetry: () => ref.invalidate(locationBookingsProvider(locationId))),
            data: (items) {
              final upcoming = items.where((booking) => booking.status.isOpen && booking.startsAt.isAfter(now));
              final past = items.where((booking) => !(booking.status.isOpen && booking.startsAt.isAfter(now)));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _group(context, actions, l10n.bookingUpcomingTitle, upcoming.toList(), now),
                  _group(context, actions, l10n.bookingPastTitle, past.toList(), now),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _group(BuildContext context, BookingActions actions, String title, List<BookingDto> items, DateTime now) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: AmansiSpacing.s),
          for (final booking in items)
            Padding(
              padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
              child: BookingCard(
                booking: booking,
                now: now,
                onChange: () => actions.openForm(menu, existing: booking),
                onCancel: () => actions.cancel(booking),
                onDelete: () => actions.delete(booking),
              ),
            ),
        ],
      ),
    );
  }
}
