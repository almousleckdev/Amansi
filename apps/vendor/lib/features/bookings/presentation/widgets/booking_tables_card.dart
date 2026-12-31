import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_table.dart';
import '../../data/table_choice.dart';
import '../../data/vendor_booking.dart';
import '../providers/table_choices_provider.dart';
import '../table_words.dart';
import 'table_choice_sheet.dart';

class BookingTablesCard extends ConsumerWidget {
  const BookingTablesCard({super.key, required this.entry, required this.chosen, required this.onChosen});

  final VendorBooking entry;
  final List<BookingTable>? chosen;
  final ValueChanged<List<BookingTable>>? onChosen;

  Future<void> _change(BuildContext context, List<TableChoice> choices, List<BookingTable> selected) async {
    final picked = await showAmansiModalSheet<List<BookingTable>>(
      context: context,
      backgroundColor: AmansiColors.surface,
      builder: (_) => TableChoiceSheet(choices: choices, selected: selected, guests: entry.booking.partySize),
    );
    if (picked != null) onChosen?.call(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final choices = onChosen == null
        ? const <TableChoice>[]
        : ref.watch(tableChoicesProvider(entry.id)).valueOrNull ?? const <TableChoice>[];
    final proposed = [
      for (final choice in choices)
        if (choice.proposed) choice.table,
    ];
    final tables = chosen ?? (entry.isAccepted ? entry.tables : proposed);
    if (tables.isEmpty && choices.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
      child: AmansiSectionCard(
        child: AmansiDetailRow(
          icon: AmansiIcons.table,
          label: tables.isEmpty ? l10n.tableFactLabel : l10n.placesCount(tables.seats),
          value: tables.isNotEmpty
              ? tables.summary(l10n)
              : entry.isAccepted
              ? l10n.withoutTable
              : l10n.noFreeTable,
          trailing: choices.isEmpty
              ? null
              : Text(
                  l10n.changeTableAction,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primarySoft),
                ),
          onTap: choices.isEmpty ? null : () => _change(context, choices, tables),
        ),
      ),
    );
  }
}
