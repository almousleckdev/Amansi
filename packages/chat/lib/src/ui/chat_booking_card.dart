import 'dart:async';

import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_booking.dart';
import '../state/chat_booking_page_provider.dart';

class ChatBookingCard extends ConsumerWidget {
  const ChatBookingCard({super.key, required this.booking});

  final ChatBooking booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = BookingStrings.of(context);
    final page = ref.watch(chatBookingPageProvider);
    final facts = [strings.guests(booking.partySize), if (booking.tables.isNotEmpty) strings.tables(booking.tables)];
    return Container(
      padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, 0, AmansiSpacing.m, AmansiSpacing.s),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AmansiColors.shimmerBase)),
      ),
      child: AmansiTappable(
        onTap: page == null
            ? null
            : () => unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page(booking.id)))),
        child: BookingMomentRow(
          startsAt: booking.startsAt,
          details: [facts.join(', ')],
          trailing: page == null
              ? null
              : const AmansiIcon(AmansiIcons.chevronRight, size: 20, color: AmansiColors.textMuted),
        ),
      ),
    );
  }
}
