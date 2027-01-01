import 'package:amansi_bookings/amansi_bookings.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/table_choice.dart';

extension TableWords on BookingTable {
  String label(AppLocalizations l10n) => l10n.tableLabel(number);

  String places(AppLocalizations l10n) => [l10n.placesCount(seats), ?area].join(', ');
}

extension ProposedTables on Iterable<TableChoice> {
  List<BookingTable> get proposed => [
    for (final choice in this)
      if (choice.proposed) choice.table,
  ];
}
