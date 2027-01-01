import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_booking.dart';
import '../attendance_words.dart';
import '../screens/booking_details_screen.dart';
import 'package:intl/intl.dart';

class AgendaBookingRow extends StatelessWidget {
  const AgendaBookingRow({super.key, required this.entry});

  final VendorBooking entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final strings = BookingStrings.of(context);
    final booking = entry.booking;
    return AmansiTappable(
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookingDetailsScreen(entry: entry))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
        child: Row(
          children: [
            Text(
              formatOperatingTime(booking.startsAt),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
            ),
            const SizedBox(width: AmansiSpacing.s),
            AmansiAvatar(imageUrl: entry.client?.avatarUrl, size: 40, backgroundColor: AmansiColors.surfaceMuted),
            const SizedBox(width: AmansiSpacing.s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.client?.name ?? l10n.unknownCustomer,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
                  ),
                  Text(
                    '${strings.guests(booking.partySize)}, ${strings.purpose(booking)}',
                    style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AmansiSpacing.s),
            AmansiRowTrailing(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: AmansiSpacing.xs,
                children: [
                  if (entry.tables.isNotEmpty)
                    Text(
                      toBeginningOfSentenceCase(entry.tables.names(strings)),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AmansiColors.primarySoft,
                      ),
                    ),
                  AmansiStatusPill(label: entry.attendanceLabel(l10n), tone: entry.attendanceTone),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
