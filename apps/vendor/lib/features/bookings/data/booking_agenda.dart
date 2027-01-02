import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'dart:math';

import 'hour_load.dart';
import 'vendor_booking.dart';

class BookingAgenda {
  const BookingAgenda({
    required this.date,
    required this.seats,
    required this.tables,
    this.waiting = 0,
    required this.bookedDays,
    required this.bookings,
  });

  static const _eveningHour = 17;

  factory BookingAgenda.fromJson(Map<String, dynamic> json) => BookingAgenda(
    date: _dayFrom(json['date'] as String),
    seats: (json['seats'] as num).toInt(),
    tables: (json['tables'] as num?)?.toInt() ?? 0,
    waiting: (json['waiting'] as num?)?.toInt() ?? 0,
    bookedDays: {for (final day in json['bookedDays'] as List<dynamic>) _dayFrom(day as String)},
    bookings: [
      for (final booking in json['bookings'] as List<dynamic>) VendorBooking.fromJson(booking as Map<String, dynamic>),
    ],
  );

  static DateTime _dayFrom(String day) => DateTime.parse('${day}T00:00:00Z');

  final DateTime date;
  final int seats;
  final int tables;
  final int waiting;
  final Set<DateTime> bookedDays;
  final List<VendorBooking> bookings;

  DateTime? nextBookedDayAfter(DateTime day) =>
      (bookedDays.where((booked) => booked.isAfter(day)).toList()..sort()).firstOrNull;

  int get guests => bookings.fold(0, (total, entry) => total + entry.booking.partySize);

  int get freeTables {
    final held = {
      for (final entry in bookings)
        if (entry.keepsItsTable)
          for (final table in entry.tables) table.id,
    };
    return max(0, tables - held.length);
  }

  List<VendorBooking> get midday => bookings.where((entry) => !_isEvening(entry)).toList();

  List<VendorBooking> get evening => bookings.where(_isEvening).toList();

  static bool _isEvening(VendorBooking entry) => operatingTime(entry.booking.startsAt).hour >= _eveningHour;

  List<HourLoad> get hours {
    if (bookings.isEmpty) return const [];
    final first = bookings.map((entry) => _hourOf(entry.booking.startsAt)).reduce(_earlier);
    final end = bookings.map((entry) => entry.endsAt).reduce(_later);
    return [
      for (var hour = first; hour.isBefore(end); hour = hour.add(const Duration(hours: 1)))
        HourLoad(startsAt: hour, guests: _mostGuestsFrom(hour)),
    ];
  }

  int _mostGuestsFrom(DateTime hour) {
    final arrivals = bookings.map((entry) => entry.booking.startsAt).where((start) => _hourOf(start) == hour);
    return [hour, ...arrivals].map(_guestsAt).reduce(max);
  }

  int _guestsAt(DateTime moment) =>
      bookings.where((entry) => entry.isSeatedAt(moment)).fold(0, (guests, entry) => guests + entry.booking.partySize);

  static DateTime _hourOf(DateTime moment) {
    final utc = moment.toUtc();
    return DateTime.utc(utc.year, utc.month, utc.day, utc.hour);
  }

  static DateTime _earlier(DateTime one, DateTime other) => one.isBefore(other) ? one : other;

  static DateTime _later(DateTime one, DateTime other) => one.isAfter(other) ? one : other;
}
