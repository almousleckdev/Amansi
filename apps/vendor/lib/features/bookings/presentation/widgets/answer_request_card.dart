import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/booking_view.dart';
import '../../data/vendor_booking.dart';
import '../providers/booking_list_providers.dart';
import '../providers/table_choices_provider.dart';
import '../providers/waiting_bookings_provider.dart';
import '../screens/booking_details_screen.dart';
import '../screens/booking_list_screen.dart';
import '../table_words.dart';
import 'booking_actions.dart';

class AnswerRequestCard extends ConsumerWidget {
  const AnswerRequestCard({super.key});

  static const _title = TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AmansiColors.surface);
  static const _detail = TextStyle(fontSize: 13, color: AmansiColors.surface);

  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  Widget _header(BuildContext context, AppLocalizations l10n, int waiting) => AmansiTappable(
    onTap: () => _open(context, const BookingListScreen(view: BookingView.requests)),
    child: Row(
      children: [
        Expanded(child: Text(l10n.toAnswerTitle, style: _title)),
        Text(l10n.firstOfRequests(waiting), style: _detail),
        const AmansiIcon(AmansiIcons.chevronRight, size: 18, color: AmansiColors.surface),
      ],
    ),
  );

  Widget _request(BuildContext context, AppLocalizations l10n, VendorBooking entry) {
    final strings = BookingStrings.of(context);
    final booking = entry.booking;
    final dishes = booking.items.fold(0, (total, item) => total + item.quantity);
    return AmansiTappable(
      onTap: () => _open(context, BookingDetailsScreen(entry: entry)),
      child: Row(
        children: [
          AmansiAvatar(imageUrl: entry.client?.avatarUrl, size: 44),
          const SizedBox(width: AmansiSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.client?.name ?? l10n.unknownCustomer, style: _title),
                Text(strings.moment(booking.startsAt), style: _detail),
                Text(
                  [
                    strings.guests(booking.partySize),
                    strings.purpose(booking),
                    if (dishes > 0) strings.dishes(dishes),
                  ].join(', '),
                  style: _detail,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final waiting = ref.watch(waitingBookingsProvider).valueOrNull ?? 0;
    if (waiting == 0) return const SizedBox.shrink();
    final first = ref.watch(bookingListProviders[BookingView.requests]!).valueOrNull?.items.firstOrNull;
    final canAnswer = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.bookingUpdate) ?? false),
    );
    return Container(
      margin: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, 0),
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(color: AmansiColors.primary, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AmansiSpacing.m,
        children: [
          _header(context, l10n, waiting),
          if (first != null) _request(context, l10n, first),
          if (first != null && canAnswer)
            BookingActions(
              key: ValueKey(first.id),
              booking: first.booking,
              tables: ref.watch(tableChoicesProvider(first.id)).valueOrNull?.proposed ?? const [],
              onDark: true,
            )
          else
            Text(l10n.requestsCloseNote, style: _detail),
        ],
      ),
    );
  }
}
