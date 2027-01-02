import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_visit.dart';
import '../people_words.dart';

class VisitedPlaceCard extends StatelessWidget {
  const VisitedPlaceCard({super.key, required this.visit, this.footer});

  final TableVisit visit;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TablePlaceCard(
      number: visit.tableNumber,
      title: visit.restaurant.businessName,
      detail: '${visit.restaurant.locationName}, ${peopleWords(l10n, visit.partySize)}',
      trailing: AmansiStatusPill(
        label: visit.isOpen ? l10n.tableVisitOpen : l10n.tableVisitEnded,
        tone: visit.isOpen ? AmansiStatusTone.positive : AmansiStatusTone.neutral,
      ),
      footer: footer,
    );
  }
}
