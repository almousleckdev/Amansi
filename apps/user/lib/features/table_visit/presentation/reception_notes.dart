import '../../../l10n/generated/app_localizations.dart';
import '../application/table_reception.dart';

List<String> receptionNotes(AppLocalizations l10n, TableReception reception) => [
  if (reception.hasArrived) l10n.tableArrivalNoted,
  if (reception.bookedTables.isNotEmpty)
    l10n.tableYoursIsElsewhere(reception.bookedTables.length, reception.bookedTables.join(', ')),
  if (reception.dishes.count > 0) l10n.tableBookedDishesReady(reception.dishes.count),
  if (reception.dishes.missing.isNotEmpty) l10n.tableBookedDishesMissing(reception.dishes.missing.join(', ')),
];
