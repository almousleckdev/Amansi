import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../profile/presentation/providers/customer_profile_provider.dart';
import '../../../restaurant/presentation/providers/restaurant_menu_provider.dart';
import '../../application/booking_draft.dart';
import '../providers/booking_providers.dart';
import '../widgets/booking_actions.dart';
import '../widgets/booking_bottom_actions.dart';
import '../widgets/my_booking_card.dart';

class BookingScreen extends ConsumerWidget {
  const BookingScreen({super.key, required this.bookingId});

  final String bookingId;

  List<Widget> _sections(BuildContext context, WidgetRef ref, BookingDto booking, DateTime now) {
    final l10n = AppLocalizations.of(context);
    final strings = BookingStrings.of(context);
    final note = booking.note;
    return [
      if (booking.tableChangedAt != null && booking.tables.isNotEmpty && booking.isComingAt(now))
        AmansiNote(
          icon: AmansiIcons.table,
          title: l10n.bookingTableChangedTitle,
          message: l10n.bookingTableChangedBody(strings.atTables(booking.tables.numbers)),
          margin: const EdgeInsets.only(bottom: AmansiSpacing.m),
        ),
      MyBookingCard(booking: booking, now: now),
      if (booking.items.isNotEmpty) ...[
        const SizedBox(height: AmansiSpacing.m),
        BookingDishesCard(
          title: l10n.bookingMyDishesTitle,
          lines: [for (final item in booking.items) BookingDishLine(item: item)],
          total: booking.estimatedTotal.format(l10n.localeName),
        ),
      ],
      if (booking.extras.isNotEmpty) ...[
        const SizedBox(height: AmansiSpacing.m),
        BookingExtrasCard(extras: booking.extras),
      ],
      if (note != null) ...[
        const SizedBox(height: AmansiSpacing.m),
        AmansiSectionCard(title: l10n.bookingNoteLabel, child: Text(note)),
      ],
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final provider = bookingProvider(bookingId);
    final found = ref.watch(provider);
    final booking = found.valueOrNull;
    final menu = booking == null ? null : ref.watch(restaurantMenuProvider(booking.locationId)).valueOrNull;
    ref.watch(customerProfileProvider);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.bookingScreenTitle),
      body: found.whenKeepingData(
        loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(provider)),
        data: (booking) => AmansiRefreshableList(
          onRefresh: () => refreshOrExplain(context, () => ref.refresh(provider.future)),
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: _sections(context, ref, booking, now),
        ),
      ),
      bottomNavigationBar: booking == null
          ? null
          : BookingBottomActions(
              booking: booking,
              now: now,
              actions: BookingActions(context, ref, locationId: booking.locationId),
              onChange: menu == null
                  ? null
                  : () => BookingActions(
                      context,
                      ref,
                      locationId: booking.locationId,
                    ).openForm(menu, draft: BookingDraft.fromBooking(booking), existing: booking),
            ),
    );
  }
}
