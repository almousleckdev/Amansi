import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../profile/presentation/providers/customer_profile_provider.dart';
import '../../data/table_watch.dart';
import '../providers/booking_providers.dart';
import '../party_words.dart';
import '../providers/party_providers.dart';
import '../providers/table_watches_provider.dart';
import '../widgets/booking_row.dart';
import '../widgets/table_watch_card.dart';
import 'booking_screen.dart';
import 'party_screen.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  static const _loadBefore = 240.0;

  List<Widget> _group(BuildContext context, String title, List<BookingDto> bookings) => [
    if (bookings.isNotEmpty) ...[
      Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      for (final booking in bookings)
        BookingRow(
          key: ValueKey(booking.id),
          booking: booking,
          place: booking.businessDisplayName,
          onOpen: () =>
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookingScreen(bookingId: booking.id))),
        ),
      const SizedBox(height: AmansiSpacing.l),
    ],
  ];

  List<Widget> _groups(
    BuildContext context,
    AppLocalizations l10n,
    List<BookingDto> bookings,
    List<TableWatch> watches,
    List<PartyRequest> parties,
    DateTime now,
  ) {
    final coming = [...bookings.where((booking) => booking.isComingAt(now))]
      ..sort((one, other) => one.startsAt.compareTo(other.startsAt));
    return [
      if (parties.isNotEmpty) ...[
        Text(l10n.partiesTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        for (final party in parties)
          Padding(
            padding: const EdgeInsets.only(top: AmansiSpacing.s),
            child: PartySummaryCard(
              key: ValueKey(party.id),
              party: party,
              title: party.businessName,
              statusLabel: party.status.label(l10n),
              showMessage: false,
              onTap: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PartyScreen(partyId: party.id))),
            ),
          ),
        const SizedBox(height: AmansiSpacing.l),
      ],
      if (watches.isNotEmpty) ...[
        Text(l10n.watchTablesTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        for (final watch in watches)
          Padding(
            padding: const EdgeInsets.only(top: AmansiSpacing.s),
            child: TableWatchCard(key: ValueKey(watch.id), watch: watch),
          ),
        const SizedBox(height: AmansiSpacing.l),
      ],
      ..._group(context, l10n.myBookingsComing, coming),
      ..._group(context, l10n.myBookingsPast, [...bookings.where((booking) => !booking.isComingAt(now))]),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    ref.watch(customerProfileProvider);
    final watches = ref.watch(tableWatchesProvider).valueOrNull ?? const [];
    final parties = ref.watch(openPartiesProvider).valueOrNull ?? const [];
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.myBookingsTitle),
      body: ref
          .watch(myBookingsProvider)
          .whenKeepingData(
            loading: () => const ShimmerListView(),
            error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(myBookingsProvider)),
            data: (state) => state.items.isEmpty && watches.isEmpty && parties.isEmpty
                ? Center(
                    child: AmansiEmptyState(
                      icon: AmansiIcons.calendar,
                      title: l10n.myBookingsEmptyTitle,
                      message: l10n.myBookingsEmptyMessage,
                    ),
                  )
                : NotificationListener<ScrollNotification>(
                    onNotification: (scroll) {
                      if (scroll.metrics.extentAfter < _loadBefore) ref.read(myBookingsProvider.notifier).loadMore();
                      return false;
                    },
                    child: AmansiRefreshableList(
                      onRefresh: () => refreshOrExplain(context, () {
                        ref.invalidate(tableWatchesProvider);
                        ref.invalidate(openPartiesProvider);
                        return ref.refresh(myBookingsProvider.future);
                      }),
                      padding: const EdgeInsets.all(AmansiSpacing.m),
                      children: [
                        ..._groups(context, l10n, state.items, watches, parties, now),
                        if (state.loadingMore) const Center(child: ShimmerCircle(diameter: 18)),
                      ],
                    ),
                  ),
          ),
    );
  }
}
