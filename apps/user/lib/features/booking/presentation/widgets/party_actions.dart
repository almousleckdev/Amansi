import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/order_progress/current_bookings_provider.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../profile/presentation/providers/customer_profile_provider.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';
import '../../application/party_draft.dart';
import '../../data/booking_terms.dart';
import '../booking_error_message.dart';
import '../providers/booking_providers.dart';
import '../providers/party_providers.dart';
import '../screens/party_form_screen.dart';
import '../screens/party_screen.dart';

class PartyActions {
  const PartyActions(this.context, this.ref);

  final BuildContext context;
  final WidgetRef ref;

  Future<void> openForm(String locationId, BookingTerms terms, {BookingDto? again}) async {
    if (!await requireSignIn(context, ref)) return;
    if (!context.mounted) return;
    final guests = (again?.partySize ?? terms.largestParty + 1).clamp(terms.largestParty + 1, terms.largestGroup);
    final today = operatingDay(ref.read(clockProvider)());
    final draft = PartyDraft(
      day: today.add(const Duration(days: PartyDraft.soonestDays)),
      guests: guests,
      occasion: again?.occasion ?? Occasion.birthday,
      contactPhone: localDigitsOf(ref.read(customerProfileProvider).valueOrNull?.phoneNumber),
    );
    final sent = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PartyFormScreen(locationId: locationId, terms: terms, draft: draft),
      ),
    );
    if (sent != true || !context.mounted) return;
    _refresh();
    showAmansiMessage(context, AppLocalizations.of(context).partySentMessage, tone: AmansiMessageTone.success);
  }

  Future<void> again(BookingDto booking) async {
    try {
      final terms = await ref.read(partyRepositoryProvider).termsOf(booking.locationId);
      if (context.mounted) await openForm(booking.locationId, terms, again: booking);
    } on ApiException catch (error) {
      _explain(error);
    }
  }

  Future<void> open(String partyId) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PartyScreen(partyId: partyId)));

  Future<void> accept(PartyRequest party) => _change(
    () => ref.read(partyRepositoryProvider).accept(party.id, party.proposal!.id),
    done: AppLocalizations.of(context).partyAcceptedMessage,
  );

  Future<void> refuse(PartyRequest party) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.partyRefuseTitle,
      content: l10n.partyRefuseMessage,
      confirmText: party.status == PartyStatus.proposed ? l10n.partyRefuseAction : l10n.partyCancelAction,
      cancelText: l10n.bookingKeepAction,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await _change(() => ref.read(partyRepositoryProvider).cancel(party.id), done: l10n.partyCancelledMessage);
  }

  Future<void> _change(Future<void> Function() change, {required String done}) async {
    try {
      await change();
      if (context.mounted) showAmansiMessage(context, done, tone: AmansiMessageTone.success);
    } on ApiException catch (error) {
      _explain(error);
    }
    if (context.mounted) _refresh();
  }

  void _explain(ApiException error) {
    if (context.mounted) {
      showAmansiMessage(context, describeBookingError(context, error), tone: AmansiMessageTone.error);
    }
  }

  void _refresh() {
    ref.invalidate(openPartiesProvider);
    ref.invalidate(partyProvider);
    ref.invalidate(myBookingsProvider);
    ref.invalidate(locationBookingsProvider);
    ref.invalidate(currentBookingsProvider);
  }
}
