import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_setup.dart';
import '../screens/dining_table_screen.dart';
import '../table_words.dart';

class DiningTablesCard extends StatelessWidget {
  const DiningTablesCard({super.key, required this.locationId, required this.setup});

  final String locationId;
  final BookingSetup setup;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void open(DiningTableScreen screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    return AmansiSectionCard(
      title: l10n.myTablesTitle,
      subtitle: l10n.tablesSummary(setup.tablesInUse, setup.seatsInUse),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final table in setup.tables)
            AmansiMenuRow(
              key: ValueKey(table.table.id),
              icon: AmansiIcons.table,
              title: table.table.label(l10n),
              subtitle: table.table.places(l10n),
              badge: table.active ? null : AmansiStatusPill(label: l10n.tableNotUsed, tone: AmansiStatusTone.neutral),
              onTap: () => open(DiningTableScreen(locationId: locationId, saved: table)),
            ),
          AmansiTextButton(
            fontSize: 14,
            label: l10n.addTableAction,
            onPressed: () => open(DiningTableScreen(locationId: locationId, suggestedNumber: setup.nextNumber)),
          ),
        ],
      ),
    );
  }
}
