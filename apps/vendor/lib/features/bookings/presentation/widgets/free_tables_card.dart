import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_choice.dart';
import '../guest_booking_draft.dart';
import '../providers/free_tables_provider.dart';
import '../table_words.dart';
import 'tables_card.dart';

class FreeTablesCard extends ConsumerWidget {
  const FreeTablesCard({super.key, required this.locationId, required this.draft, required this.startsAt});

  final String locationId;
  final GuestBookingDraft draft;
  final DateTime startsAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wanted = (locationId: locationId, startsAt: startsAt, guests: draft.guests);
    final choices = ref.watch(freeTablesProvider(wanted)).valueOrNull ?? const <TableChoice>[];
    return TablesCard(
      tables: draft.tables ?? choices.proposed,
      choices: choices,
      guests: draft.guests,
      emptyLabel: AppLocalizations.of(context).noFreeTable,
      onChosen: draft.chooseTables,
    );
  }
}
