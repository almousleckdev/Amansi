import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../providers/open_parties_provider.dart';
import '../screens/party_request_screen.dart';
import '../party_words.dart';

class PartyRequestsCard extends ConsumerWidget {
  const PartyRequestsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final parties = ref.watch(openPartiesProvider).valueOrNull ?? const [];
    if (parties.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AmansiSpacing.s,
        children: [
          Text(l10n.partyRequestsTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          for (final party in parties)
            PartySummaryCard(
              key: ValueKey(party.request.id),
              party: party.request,
              title: party.client?.name ?? l10n.unknownCustomer,
              subtitle: party.request.locationName,
              statusLabel: party.request.status.label(l10n),
              showMessage: false,
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => PartyRequestScreen(partyId: party.request.id))),
            ),
        ],
      ),
    );
  }
}
