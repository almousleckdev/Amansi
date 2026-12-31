import '../../../l10n/generated/app_localizations.dart';
import '../data/booking_table.dart';

extension TableWords on BookingTable {
  String label(AppLocalizations l10n) => l10n.tableLabel(number);

  String places(AppLocalizations l10n) => [l10n.placesCount(seats), ?area].join(' · ');
}

extension TableListWords on Iterable<BookingTable> {
  String summary(AppLocalizations l10n) => map((table) => table.label(l10n)).join(', ');

  int get seats => fold(0, (total, table) => total + table.seats);
}
