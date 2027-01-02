import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/application/past_dish.dart';
import 'booking_actions.dart';
import 'party_actions.dart';

class BookingBottomActions extends StatelessWidget {
  const BookingBottomActions({
    super.key,
    required this.booking,
    required this.now,
    required this.actions,
    required this.onChange,
  });

  final BookingDto booking;
  final DateTime now;
  final BookingActions actions;
  final VoidCallback? onChange;

  Future<void> _delete(BuildContext context) async {
    if (await actions.delete(booking) && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!booking.isComingAt(now)) {
      return AmansiBottomBar(
        child: Row(
          spacing: AmansiSpacing.s,
          children: [
            Expanded(
              child: AmansiButton(
                label: l10n.bookingDeleteAction,
                secondary: true,
                pill: true,
                foregroundColor: AmansiColors.danger,
                onPressed: () => _delete(context),
              ),
            ),
            Expanded(
              child: AmansiButton(
                label: l10n.bookAgainAction,
                pill: true,
                onPressed: () => booking.partyId != null
                    ? PartyActions(context, actions.ref).again(booking)
                    : actions.bookAgain(
                        PastDish.ofBooking(booking.items),
                        partySize: booking.partySize,
                        occasion: booking.occasion,
                      ),
              ),
            ),
          ],
        ),
      );
    }
    if (!booking.isOpenAt(now)) return const SizedBox.shrink();
    return AmansiBottomBar(
      child: Row(
        spacing: AmansiSpacing.s,
        children: [
          Expanded(
            child: AmansiButton(
              label: l10n.bookingCancelShortAction,
              secondary: true,
              pill: true,
              foregroundColor: AmansiColors.danger,
              onPressed: () => actions.cancel(booking),
            ),
          ),
          Expanded(
            child: switch (booking.partyId) {
              final partyId? => AmansiButton(
                label: l10n.partySeeProposal,
                pill: true,
                onPressed: () => PartyActions(context, actions.ref).open(partyId),
              ),
              null => AmansiButton(label: l10n.bookingEditAction, pill: true, onPressed: onChange),
            },
          ),
        ],
      ),
    );
  }
}
