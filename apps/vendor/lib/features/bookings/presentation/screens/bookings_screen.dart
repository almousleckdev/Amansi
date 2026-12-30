import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/page_tabs.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../restaurant/presentation/providers/has_several_locations_provider.dart';
import '../../data/booking_view.dart';
import '../booking_view_words.dart';
import '../providers/booking_list_providers.dart';
import '../providers/waiting_bookings_provider.dart';
import '../refresh_bookings.dart';
import '../widgets/booking_ticket.dart';

class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key, this.initialView = BookingView.requests});

  final BookingView initialView;

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> with PeriodicRefresh {
  late BookingView _view = widget.initialView;

  @override
  void refreshFromServer() {
    if (!ref.read(appInForegroundProvider)()) return;
    unawaited(ref.read(bookingListProviders[_view]!.notifier).refreshUnlessScrolled());
    unawaited(ref.read(waitingBookingsProvider.notifier).refreshQuietly());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final provider = bookingListProviders[_view]!;
    final canAnswer = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.bookingUpdate) ?? false),
    );
    final severalLocations = ref.watch(hasSeveralLocationsProvider);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.bookingsTitle),
      body: Column(
        children: [
          PageTabs(
            labels: [for (final view in BookingView.values) view.label(l10n)],
            badgeCounts: {BookingView.requests.index: ref.watch(waitingBookingsProvider).valueOrNull ?? 0},
            selectedIndex: _view.index,
            onChanged: (index) => setState(() => _view = BookingView.values[index]),
          ),
          Expanded(
            child: PagedListView(
              key: ValueKey(_view),
              list: ref.watch(provider),
              onRetry: () => ref.invalidate(provider),
              onRefresh: () => refreshBookings(ref),
              onLoadMore: () => unawaited(ref.read(provider.notifier).loadMore()),
              empty: AmansiEmptyState(
                icon: AmansiIcons.calendar,
                title: _view.emptyTitle(l10n),
                message: _view.emptyMessage(l10n),
              ),
              builder: (bookings) => [
                for (final booking in bookings)
                  Padding(
                    key: ValueKey(booking.id),
                    padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
                    child: BookingTicket(
                      booking: booking,
                      place: severalLocations ? booking.locationName : null,
                      canAnswer: canAnswer && _view == BookingView.requests && booking.isOpenAt(now),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
