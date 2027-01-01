import 'package:intl/intl.dart';
import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_choice.dart';
import 'table_choice_sheet.dart';

class TablesCard extends StatelessWidget {
  const TablesCard({
    super.key,
    required this.tables,
    required this.choices,
    required this.guests,
    required this.emptyLabel,
    required this.onChosen,
  });

  final List<BookingTable> tables;
  final List<TableChoice> choices;
  final int guests;
  final String emptyLabel;
  final ValueChanged<List<BookingTable>>? onChosen;

  Future<void> _change(BuildContext context) async {
    final picked = await TableChoiceSheet.show(context, choices: choices, current: tables, guests: guests);
    if (picked != null) onChosen?.call(picked.tables);
  }

  @override
  Widget build(BuildContext context) {
    if (tables.isEmpty && choices.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
      child: AmansiSectionCard(
        child: AmansiDetailRow(
          icon: AmansiIcons.table,
          label: tables.isEmpty ? l10n.tableFactLabel : l10n.placesCount(tables.seats),
          value: tables.isEmpty ? emptyLabel : toBeginningOfSentenceCase(tables.names(BookingStrings.of(context))),
          trailing: choices.isEmpty
              ? null
              : Text(
                  l10n.changeTableAction,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primarySoft),
                ),
          onTap: choices.isEmpty ? null : () => _change(context),
        ),
      ),
    );
  }
}
