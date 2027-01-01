import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'booking_moment_row.dart';
import 'booking_dish_strip.dart';
import 'booking_dto.dart';
import 'booking_status_pill.dart';
import 'strings/booking_strings.dart';

class BookingSummary extends StatelessWidget {
  const BookingSummary({super.key, required this.booking, this.detail, this.showDishes = true});

  final BookingDto booking;
  final String? detail;
  final bool showDishes;

  @override
  Widget build(BuildContext context) {
    final strings = BookingStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BookingMomentRow(
          startsAt: booking.startsAt,
          details: ['${strings.guests(booking.partySize)}, ${strings.purpose(booking)}', ?detail],
          trailing: BookingStatusPill(booking: booking),
        ),
        if (showDishes && booking.items.isNotEmpty) ...[
          const SizedBox(height: AmansiSpacing.m),
          BookingDishStrip(booking: booking),
        ],
        if (booking.reason case final reason?) ...[
          const SizedBox(height: AmansiSpacing.s),
          Text(strings.reason(reason), style: const TextStyle(color: AmansiColors.danger, fontSize: 13)),
        ],
      ],
    );
  }
}
