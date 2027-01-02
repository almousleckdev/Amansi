import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/actions/open_restaurant_chat.dart';
import '../screens/booking_screen.dart';
import 'party_actions.dart';

class PartyBottomActions extends ConsumerStatefulWidget {
  const PartyBottomActions({super.key, required this.party});

  final PartyRequest party;

  @override
  ConsumerState<PartyBottomActions> createState() => _PartyBottomActionsState();
}

class _PartyBottomActionsState extends ConsumerState<PartyBottomActions> {
  bool _accepting = false;

  Future<void> _accept() async {
    setState(() => _accepting = true);
    await PartyActions(context, ref).accept(widget.party);
    if (mounted) setState(() => _accepting = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final party = widget.party;
    final bookingId = party.bookingId;
    if (bookingId == null && !party.status.isOpen) return const SizedBox.shrink();
    return AmansiBottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AmansiSpacing.s,
        children: [
          if (bookingId != null)
            AmansiButton(
              label: l10n.bookingSeeAction,
              pill: true,
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => BookingScreen(bookingId: bookingId))),
            ),
          if (party.status == PartyStatus.proposed)
            AmansiButton(label: l10n.partyAcceptAction, pill: true, loading: _accepting, onPressed: _accept),
          AmansiTextButton(
            label: l10n.partyMessageAction,
            onPressed: () => openRestaurantChat(context, ref, businessId: party.businessId),
          ),
          if (party.status.isOpen)
            AmansiTextButton(
              label: party.status == PartyStatus.proposed ? l10n.partyRefuseAction : l10n.partyCancelAction,
              color: AmansiColors.danger,
              onPressed: _accepting ? null : () => PartyActions(context, ref).refuse(party),
            ),
        ],
      ),
    );
  }
}
