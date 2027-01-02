import 'dart:async';

import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/ask_in_sheet.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_choice.dart';
import '../../data/vendor_party.dart';
import '../booking_refusal.dart';
import '../party_offer_draft.dart';
import '../providers/party_tables_provider.dart';
import '../refresh_bookings.dart';
import 'party_asked.dart';
import 'party_offer_card.dart';
import '../table_words.dart';

class PartyAnswerForm extends ConsumerStatefulWidget {
  const PartyAnswerForm({super.key, required this.party});

  final VendorParty party;

  @override
  ConsumerState<PartyAnswerForm> createState() => _PartyAnswerFormState();
}

class _PartyAnswerFormState extends ConsumerState<PartyAnswerForm> with ApiActionRunner {
  late final _draft = PartyOfferDraft(_request);

  PartyRequest get _request => widget.party.request;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  List<TableChoice> get _choices =>
      ref.read(partyTablesProvider((partyId: _request.id, startsAt: _draft.startsAt))).valueOrNull ?? const [];

  Future<void> _send() async {
    final sent = await run(
      () => ref.read(partyRepositoryProvider).propose(_request.id, _draft.offer(_choices.proposed)),
    );
    if (!mounted) return;
    unawaited(refreshBookings(ref));
    if (!sent) return;
    showAmansiMessage(context, AppLocalizations.of(context).proposalSentMessage, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  Future<void> _refuse() async {
    final l10n = AppLocalizations.of(context);
    final refused = await askInSheet(
      context,
      title: l10n.declinePartyTitle,
      message: l10n.customerReadsReason,
      reasons: [l10n.fullyBookedReason, l10n.closedThatDayReason],
      otherReason: l10n.otherReason,
      hintText: l10n.messageToCustomer,
      maxLength: BookingRefusal.maxReasonLength,
      submitLabel: l10n.refuseAction,
      dismissLabel: l10n.keepRequestAction,
      doneMessage: l10n.partyDeclinedMessage,
      send: (reason) => ref.read(partyRepositoryProvider).decline(_request.id, reason),
    );
    if (!mounted) return;
    unawaited(refreshBookings(ref));
    if (refused) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SaveScaffold(
      title: l10n.partyRequestTitle,
      draft: _draft,
      saving: busy,
      saveLabel: l10n.sendProposalAction,
      onSave: _send,
      builder: (_) => [
        PartyAsked(party: widget.party),
        PartyOfferCard(party: _request, draft: _draft),
        const SizedBox(height: AmansiSpacing.m),
        ActionButton.secondary(label: l10n.refuseAction, foregroundColor: AmansiColors.danger, onPressed: _refuse),
      ],
    );
  }
}
