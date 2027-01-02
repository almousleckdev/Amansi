import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/forms/whole_amount.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_choice.dart';
import '../party_offer_draft.dart';
import '../providers/free_times_provider.dart';
import '../providers/party_tables_provider.dart';
import 'table_choice_sheet.dart';
import '../table_words.dart';

class PartyOfferCard extends ConsumerWidget {
  const PartyOfferCard({super.key, required this.party, required this.draft});

  final PartyRequest party;
  final PartyOfferDraft draft;

  Future<void> _chooseTables(BuildContext context, List<TableChoice> choices) async {
    final pick = await TableChoiceSheet.show(
      context,
      choices: choices,
      current: draft.tablesOr(choices.proposed),
      guests: party.partySize,
    );
    if (pick != null && context.mounted) draft.chooseTables(pick.tables);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final strings = BookingStrings.of(context);
    final day = operatingDay(party.startsAt);
    final hours = ref.watch(freeTimesProvider((locationId: party.locationId, day: day, guests: 1))).valueOrNull;
    final choices =
        ref.watch(partyTablesProvider((partyId: party.id, startsAt: draft.startsAt))).valueOrNull ?? const [];
    final tables = draft.tablesOr(choices.proposed);
    const gap = SizedBox(height: AmansiSpacing.m);
    return AmansiSectionCard(
      title: l10n.yourProposalTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BookingHourRow(
            slots: [for (final hour in hours ?? const <SlotDto>[]) hour.regardlessOfSeats],
            selectedStart: draft.startsAt,
            onChosen: (hour) => draft.changeHour(hour.startsAt),
          ),
          gap,
          AmansiSwitchRow(
            title: strings.wholeAddress,
            subtitle: l10n.wholeAddressHint,
            value: draft.wholeAddress,
            onChanged: (whole) => draft.keepWholeAddress(whole: whole),
          ),
          if (!draft.wholeAddress && choices.isNotEmpty) ...[
            gap,
            AmansiDetailRow(
              icon: AmansiIcons.table,
              label: strings.placeLabel,
              value: tables.isEmpty
                  ? l10n.chooseTablesTitle
                  : '${tables.names(strings)}, ${l10n.placesCount(tables.seats)}',
              onTap: () => _chooseTables(context, choices),
            ),
          ],
          gap,
          AmansiTextField(
            label: strings.pricePerPerson,
            hintText: l10n.optionalPriceHint,
            controller: draft.price,
            keyboardType: TextInputType.number,
            inputFormatters: wholeAmountFormatters,
          ),
          gap,
          AmansiTextField(
            label: l10n.includedLabel,
            hintText: l10n.includedHint,
            controller: draft.included,
            minLines: 3,
            maxLines: 6,
            maxLength: PartyProposal.longestIncluded,
          ),
          MutedNote(l10n.proposalNote),
        ],
      ),
    );
  }
}
