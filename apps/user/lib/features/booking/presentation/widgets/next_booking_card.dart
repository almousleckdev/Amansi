import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';

class NextBookingCard extends StatelessWidget {
  const NextBookingCard({super.key, required this.booking, required this.onMessage, required this.onOpen});

  final BookingDto booking;
  final VoidCallback onMessage;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tables = booking.tables;
    return AmansiSectionCard(
      child: Column(
        children: [
          BookingSummary(
            booking: booking,
            detail: tables.isEmpty ? null : toBeginningOfSentenceCase(tables.names(BookingStrings.of(context))),
            showDishes: false,
          ),
          const SizedBox(height: AmansiSpacing.m),
          Row(
            spacing: AmansiSpacing.s,
            children: [
              Expanded(
                child: AmansiButton(
                  label: l10n.bookingMessageAction,
                  secondary: true,
                  pill: true,
                  onPressed: onMessage,
                ),
              ),
              Expanded(
                flex: 2,
                child: AmansiButton(label: l10n.bookingSeeAction, pill: true, onPressed: onOpen),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
