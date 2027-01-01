import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../guest_booking_draft.dart';
import '../providers/operating_today_provider.dart';

class BookingWishCard extends ConsumerWidget {
  const BookingWishCard({super.key, required this.draft, required this.mostGuests});

  final GuestBookingDraft draft;
  final int mostGuests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AmansiSectionCard(
      child: Column(
        children: [
          BookingDayRow(today: ref.watch(operatingTodayProvider), selected: draft.day, onChosen: draft.changeDay),
          const AmansiDivider(),
          SeatStepperRow(
            icon: AmansiIcons.guests,
            label: BookingStrings.of(context).guests(draft.guests),
            count: draft.guests,
            least: 1,
            most: mostGuests,
            onChanged: draft.changeGuests,
          ),
        ],
      ),
    );
  }
}
