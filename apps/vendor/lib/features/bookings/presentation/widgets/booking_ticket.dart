import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/highlighted_note.dart';
import '../screens/booking_details_screen.dart';
import 'booking_actions.dart';

class BookingTicket extends StatelessWidget {
  const BookingTicket({super.key, required this.booking, required this.canAnswer, this.place});

  final BookingDto booking;
  final bool canAnswer;
  final String? place;

  @override
  Widget build(BuildContext context) => AmansiTappable(
    onTap: () =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookingDetailsScreen(booking: booking))),
    child: AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookingSummary(booking: booking, place: place),
          if (booking.note case final note?) HighlightedNote(note: note),
          if (canAnswer) ...[const SizedBox(height: AmansiSpacing.m), BookingActions(booking: booking)],
        ],
      ),
    ),
  );
}
