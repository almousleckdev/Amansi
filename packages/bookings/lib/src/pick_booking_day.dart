import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'strings/booking_strings.dart';

const bookingDaysAhead = 60;

Future<DateTime?> pickBookingDay(BuildContext context, {required DateTime today, required DateTime selected}) async {
  final first = DateTime(today.year, today.month, today.day);
  final last = DateTime(today.year, today.month, today.day + bookingDaysAhead);
  final wanted = DateTime(selected.year, selected.month, selected.day);
  final picked = await showAmansiDatePicker(
    context: context,
    initialDate: wanted.isBefore(first)
        ? first
        : wanted.isAfter(last)
        ? last
        : wanted,
    firstDate: first,
    lastDate: last,
    doneLabel: BookingStrings.of(context).doneLabel,
  );
  return picked == null ? null : DateTime.utc(picked.year, picked.month, picked.day);
}
