import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_table.dart';
import '../../data/table_choice.dart';
import '../../data/vendor_booking.dart';
import '../providers/table_choices_provider.dart';
import '../table_words.dart';
import 'tables_card.dart';

class BookingTablesCard extends ConsumerWidget {
  const BookingTablesCard({super.key, required this.entry, required this.chosen, required this.onChosen});

  final VendorBooking entry;
  final List<BookingTable>? chosen;
  final ValueChanged<List<BookingTable>>? onChosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final choices = onChosen == null
        ? const <TableChoice>[]
        : ref.watch(tableChoicesProvider(entry.id)).valueOrNull ?? const <TableChoice>[];
    return TablesCard(
      tables: chosen ?? (entry.isAccepted ? entry.tables : choices.proposed),
      choices: choices,
      guests: entry.booking.partySize,
      emptyLabel: entry.isAccepted ? l10n.withoutTable : l10n.noFreeTable,
      onChosen: onChosen,
    );
  }
}
