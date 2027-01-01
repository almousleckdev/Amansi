import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'booking_dto.dart';
import 'booking_status.dart';
import 'strings/booking_strings.dart';

class BookingStatusPill extends StatelessWidget {
  const BookingStatusPill({super.key, required this.booking});

  final BookingDto booking;

  AmansiStatusTone get _tone => switch (booking.status) {
    BookingStatus.accepted => AmansiStatusTone.positive,
    BookingStatus.declined || BookingStatus.cancelled => AmansiStatusTone.negative,
    BookingStatus.pending => AmansiStatusTone.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final strings = BookingStrings.of(context);
    return AmansiStatusPill(
      label: booking.unanswered ? strings.unanswered : strings.status(booking.status),
      tone: _tone,
    );
  }
}
