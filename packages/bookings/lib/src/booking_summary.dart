import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'booking_date_badge.dart';
import 'booking_dish_strip.dart';
import 'booking_dto.dart';
import 'booking_status.dart';
import 'strings/booking_strings.dart';

class BookingSummary extends StatelessWidget {
  const BookingSummary({super.key, required this.booking, this.detail, this.showDishes = true});

  final BookingDto booking;
  final String? detail;
  final bool showDishes;

  AmansiStatusTone get _tone => switch (booking.status) {
    BookingStatus.accepted => AmansiStatusTone.positive,
    BookingStatus.declined || BookingStatus.cancelled => AmansiStatusTone.negative,
    BookingStatus.pending => AmansiStatusTone.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final strings = BookingStrings.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final when = operatingTime(booking.startsAt);
    final weekday = toBeginningOfSentenceCase(DateFormat.EEEE(localeName).format(when), localeName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            BookingDateBadge(month: DateFormat.MMM(localeName).format(when).toUpperCase(), day: '${when.day}'),
            const SizedBox(width: AmansiSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$weekday · ${formatOperatingTime(booking.startsAt)}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${strings.guests(booking.partySize)} · ${strings.occasion(booking.occasion)}',
                    style: const TextStyle(color: AmansiColors.textMuted),
                  ),
                  if (detail case final detail?) Text(detail, style: const TextStyle(color: AmansiColors.textMuted)),
                ],
              ),
            ),
            const SizedBox(width: AmansiSpacing.s),
            AmansiRowTrailing(
              child: AmansiStatusPill(
                label: booking.unanswered ? strings.unanswered : strings.status(booking.status),
                tone: _tone,
              ),
            ),
          ],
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
