import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../party_words.dart';
import '../providers/party_providers.dart';
import '../widgets/party_bottom_actions.dart';

class PartyScreen extends ConsumerWidget {
  const PartyScreen({super.key, required this.partyId});

  final String partyId;

  List<Widget> _sections(AppLocalizations l10n, PartyRequest party) => [
    PartySummaryCard(
      party: party,
      title: party.businessName,
      subtitle: party.locationName,
      statusLabel: party.status.label(l10n),
    ),
    if (party.proposal case final proposal?)
      PartyProposalCard(
        title: l10n.partyProposalTitle,
        proposal: proposal,
        showValidity: party.status == PartyStatus.proposed,
      ),
    if (party.status == PartyStatus.waiting) AmansiNote(icon: AmansiIcons.info, message: l10n.partyPromise),
    if (party.extras.isNotEmpty) BookingExtrasCard(extras: party.extras),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = partyProvider(partyId);
    final found = ref.watch(provider);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.partyTitle),
      body: found.whenKeepingData(
        loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(provider)),
        data: (party) => AmansiRefreshableList(
          onRefresh: () => refreshOrExplain(context, () => ref.refresh(provider.future)),
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            for (final section in _sections(l10n, party))
              Padding(
                padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
                child: section,
              ),
          ],
        ),
      ),
      bottomNavigationBar: switch (found.valueOrNull) {
        final party? => PartyBottomActions(party: party),
        null => null,
      },
    );
  }
}
