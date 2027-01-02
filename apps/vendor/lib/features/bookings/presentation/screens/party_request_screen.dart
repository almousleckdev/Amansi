import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../providers/vendor_party_provider.dart';
import '../widgets/party_answer_form.dart';
import '../widgets/party_asked.dart';

class PartyRequestScreen extends ConsumerWidget {
  const PartyRequestScreen({super.key, required this.partyId});

  final String partyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = vendorPartyProvider(partyId);
    final found = ref.watch(provider);
    final canAnswer = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.bookingUpdate) ?? false),
    );
    if (found.valueOrNull case final party? when canAnswer && party.request.status.isOpen) {
      return PartyAnswerForm(key: ValueKey(party.request.proposal?.id), party: party);
    }
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.partyRequestTitle),
      body: found.when(
        loading: () => const ShimmerListView(),
        error: (error, _) => ApiErrorRetry(error: error, onRetry: () => ref.invalidate(provider)),
        data: (party) => ListView(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            PartyAsked(party: party),
            if (party.request.proposal case final proposal?)
              PartyProposalCard(title: l10n.yourProposalTitle, proposal: proposal, showValidity: false),
          ],
        ),
      ),
    );
  }
}
