import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_party.dart';
import '../../../../core/widgets/client_row.dart';
import '../party_words.dart';

class PartyAsked extends StatelessWidget {
  const PartyAsked({super.key, required this.party});

  final VendorParty party;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final request = party.request;
    const gap = SizedBox(height: AmansiSpacing.m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AmansiSectionCard(
          child: ClientRow(
            name: party.client?.name,
            avatarUrl: party.client?.avatarUrl,
            detail: l10n.visitNumber((party.client?.earlierVisits ?? 0) + 1),
            phone: request.status.isOpen ? request.contactPhone : null,
          ),
        ),
        gap,
        PartySummaryCard(party: request, title: request.locationName, statusLabel: request.status.label(l10n)),
        gap,
        if (request.extras.isNotEmpty) ...[BookingExtrasCard(extras: request.extras), gap],
      ],
    );
  }
}
