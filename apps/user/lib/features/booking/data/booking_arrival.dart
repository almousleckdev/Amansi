import 'package:amansi_bookings/amansi_bookings.dart';

import 'arrival_outcome.dart';

class BookingArrival {
  const BookingArrival({required this.outcome, this.booking});

  factory BookingArrival.fromJson(Map<String, dynamic> json) => BookingArrival(
    outcome: ArrivalOutcome.parse(json['outcome'] as String),
    booking: switch (json['booking']) {
      final Map<String, dynamic> booking => BookingDto.fromJson(booking),
      _ => null,
    },
  );

  static const notExpected = BookingArrival(outcome: ArrivalOutcome.notExpected);

  final ArrivalOutcome outcome;
  final BookingDto? booking;
}
