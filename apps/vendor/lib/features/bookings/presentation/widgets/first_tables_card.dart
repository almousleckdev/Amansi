import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/first_tables.dart';

class FirstTablesCard extends StatelessWidget {
  const FirstTablesCard({super.key, required this.tables, required this.onChanged});

  final FirstTables tables;
  final ValueChanged<FirstTables> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final free = FirstTables.most - tables.count;
    SeatStepperRow row(int seats, int count, FirstTables Function(int count) changed) => SeatStepperRow(
      key: ValueKey(seats),
      label: l10n.tablesOf(seats),
      count: count,
      least: 0,
      most: count + free,
      onChanged: (count) => onChanged(changed(count)),
    );
    return AmansiSectionCard(
      title: l10n.myTablesTitle,
      subtitle: tables.count == 0 ? l10n.firstTablesHint : l10n.tablesSummary(tables.count, tables.seats),
      child: Column(
        children: [
          row(2, tables.ofTwo, (count) => tables.copyWith(ofTwo: count)),
          row(4, tables.ofFour, (count) => tables.copyWith(ofFour: count)),
          row(8, tables.ofEight, (count) => tables.copyWith(ofEight: count)),
        ],
      ),
    );
  }
}
