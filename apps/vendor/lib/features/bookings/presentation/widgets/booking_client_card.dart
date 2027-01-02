import 'dart:async';

import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../messages/presentation/tell_chat_unavailable.dart';
import '../../data/vendor_booking.dart';
import '../../../../core/widgets/client_row.dart';

class BookingClientCard extends ConsumerWidget {
  const BookingClientCard({
    super.key,
    required this.entry,
    required this.tables,
    required this.now,
    required this.onChangeTable,
  });

  final VendorBooking entry;
  final List<BookingTable> tables;
  final DateTime now;
  final VoidCallback? onChangeTable;

  String _known(AppLocalizations l10n, BookingStrings strings) {
    if (entry.detailsErased) return l10n.guestDetailsErased;
    if (entry.booking.addedByRestaurant) return strings.addedByRestaurant;
    return l10n.visitNumber((entry.client?.earlierVisits ?? 0) + 1);
  }

  Future<void> _write(BuildContext context, WidgetRef ref) async {
    final failure = await ChatNavigation.openBooking(context, ref, bookingId: entry.id);
    if (failure != null && context.mounted) tellChatUnavailable(context);
  }

  Widget _client(BuildContext context, WidgetRef ref, AppLocalizations l10n, BookingStrings strings) => ClientRow(
    name: entry.client?.name,
    avatarUrl: entry.client?.avatarUrl,
    detail: _known(l10n, strings),
    phone: entry.detailsErased ? null : entry.booking.contactPhone,
    contacts: [
      if (entry.mayChatAt(now))
        AmansiContactButton(
          icon: AmansiIcons.chat,
          label: l10n.messageCustomerAction,
          accent: true,
          onPressed: () => unawaited(_write(context, ref)),
        ),
    ],
  );

  List<AmansiFact> _facts(AppLocalizations l10n, BookingStrings strings) {
    final booking = entry.booking;
    return [
      AmansiFact(
        label: strings.dayOf(booking.startsAt),
        value: formatOperatingTime(booking.startsAt),
        detail: strings.until(formatOperatingTime(entry.endsAt)),
      ),
      AmansiFact(label: strings.guestsLabel, value: '${booking.partySize}', detail: strings.purpose(booking)),
      AmansiFact(
        label: strings.tableLabel,
        value: tables.isEmpty ? '–' : tables.numbers.join(', '),
        detail: tables.isEmpty
            ? (entry.isAccepted ? l10n.withoutTable : l10n.noFreeTable)
            : [l10n.placesCount(tables.seats), if (tables.areas.isNotEmpty) tables.areas].join(', '),
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final strings = BookingStrings.of(context);
    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AmansiSpacing.m,
        children: [
          _client(context, ref, l10n, strings),
          AmansiFactTiles(facts: _facts(l10n, strings)),
          if (onChangeTable case final change?) ActionButton.secondary(label: l10n.changeTableTitle, onPressed: change),
        ],
      ),
    );
  }
}
