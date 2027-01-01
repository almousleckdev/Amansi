import '../../../l10n/generated/app_localizations.dart';
import '../../bookings/data/dining_table.dart';
import '../../bookings/presentation/table_words.dart';
import '../data/table_card.dart';

TableCard tableCardOf(DiningTable table, AppLocalizations l10n) =>
    TableCard(label: table.table.label(l10n), link: table.link);
