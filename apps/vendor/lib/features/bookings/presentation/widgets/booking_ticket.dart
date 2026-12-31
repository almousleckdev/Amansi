import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/highlighted_note.dart';
import '../../data/vendor_booking.dart';
import '../screens/booking_details_screen.dart';
import 'booking_actions.dart';

class BookingTicket extends StatelessWidget {
  const BookingTicket({super.key, required this.entry, required this.canAnswer, this.place});

  final VendorBooking entry;
  final bool canAnswer;
  final String? place;

  @override
  Widget build(BuildContext context) {
    final booking = entry.booking;
    final detail = [?entry.client?.name, ?place].join(' · ');
    return AmansiTappable(
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookingDetailsScreen(entry: entry))),
      child: AmansiSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookingSummary(booking: booking, detail: detail.isEmpty ? null : detail),
            if (booking.note case final note?) HighlightedNote(note: note),
            if (canAnswer) ...[const SizedBox(height: AmansiSpacing.m), BookingActions(booking: booking)],
          ],
        ),
      ),
    );
  }
}
