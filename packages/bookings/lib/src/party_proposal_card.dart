import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'booking_table_list.dart';
import 'party_proposal.dart';
import 'strings/booking_strings.dart';

class PartyProposalCard extends StatelessWidget {
  const PartyProposalCard({super.key, required this.title, required this.proposal, this.showValidity = true});

  final String title;
  final PartyProposal proposal;
  final bool showValidity;

  @override
  Widget build(BuildContext context) {
    final strings = BookingStrings.of(context);
    return AmansiSectionCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (proposal.wholeAddress || proposal.tables.isNotEmpty)
            AmansiFactRow(
              label: strings.placeLabel,
              value: proposal.wholeAddress
                  ? strings.wholeAddress
                  : toBeginningOfSentenceCase(strings.tables(proposal.tables.numbers)),
            ),
          if (proposal.pricePerPerson case final price?)
            AmansiFactRow(label: strings.pricePerPerson, value: price.format(strings.languageCode)),
          const SizedBox(height: AmansiSpacing.s),
          Text(proposal.included),
          const SizedBox(height: AmansiSpacing.s),
          Text(
            [strings.payOnSite, if (showValidity) strings.validUntil(strings.moment(proposal.validUntil))].join('. '),
            style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
          ),
        ],
      ),
    );
  }
}
