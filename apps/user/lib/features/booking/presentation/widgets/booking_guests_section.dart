import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/booking_draft.dart';
import 'booking_field_tag.dart';

class BookingGuestsSection extends StatelessWidget {
  const BookingGuestsSection({super.key, required this.partySize, required this.onChanged});

  final int partySize;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      title: l10n.bookingGuestsLabel,
      trailing: const BookingFieldTag(isRequired: true),
      child: Row(
        children: [
          const AmansiIconBadge(icon: AmansiIcons.guests),
          const SizedBox(width: AmansiSpacing.m),
          Expanded(
            child: Text(
              BookingStrings.of(context).guests(partySize),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          AmansiQuantityStepper(
            quantity: partySize,
            onIncrement: partySize < BookingDraft.maxPartySize ? () => onChanged(partySize + 1) : null,
            onDecrement: partySize > 1 ? () => onChanged(partySize - 1) : null,
          ),
        ],
      ),
    );
  }
}
