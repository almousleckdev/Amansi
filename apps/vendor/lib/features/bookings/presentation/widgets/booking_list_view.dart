import 'dart:async';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/providers/has_several_locations_provider.dart';
import '../../data/booking_view.dart';
import '../providers/booking_list_providers.dart';
import '../refresh_bookings.dart';
import 'booking_ticket.dart';

class BookingListView extends ConsumerWidget {
  const BookingListView({super.key, required this.view, required this.canAnswer});

  final BookingView view;
  final bool canAnswer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final provider = bookingListProviders[view]!;
    final severalLocations = ref.watch(hasSeveralLocationsProvider);
    final (emptyTitle, emptyMessage) = switch (view) {
      BookingView.requests => (l10n.noBookingRequestsTitle, l10n.noBookingRequestsMessage),
      BookingView.history => (l10n.noPastBookingsTitle, l10n.noPastBookingsMessage),
    };
    return PagedListView(
      list: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      onRefresh: () => refreshBookings(ref),
      onLoadMore: () => unawaited(ref.read(provider.notifier).loadMore()),
      empty: AmansiEmptyState(icon: AmansiIcons.calendar, title: emptyTitle, message: emptyMessage),
      builder: (entries) => [
        for (final entry in entries)
          Padding(
            key: ValueKey(entry.id),
            padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
            child: BookingTicket(
              entry: entry,
              place: severalLocations ? entry.booking.locationName : null,
              canAnswer: canAnswer && view == BookingView.requests && entry.booking.isOpenAt(now),
            ),
          ),
      ],
    );
  }
}
