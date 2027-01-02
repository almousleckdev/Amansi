import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class BookingRow extends StatelessWidget {
  const BookingRow({super.key, required this.booking, required this.onOpen, this.place});

  final BookingDto booking;
  final VoidCallback onOpen;
  final String? place;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AmansiSpacing.s),
    child: AmansiTappable(
      onTap: onOpen,
      child: AmansiSectionCard(
        title: place,
        child: BookingSummary(booking: booking),
      ),
    ),
  );
}
