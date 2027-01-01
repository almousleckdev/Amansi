import 'package:flutter/widgets.dart';

import '../booking_dto.dart';
import '../booking_status.dart';
import '../occasion.dart';
import 'english_booking_strings.dart';
import 'french_booking_strings.dart';

abstract class BookingStrings {
  const BookingStrings();

  static BookingStrings of(BuildContext context) => Localizations.localeOf(context).languageCode == 'en'
      ? const EnglishBookingStrings()
      : const FrenchBookingStrings();

  String occasion(Occasion occasion);
  String get notTakingBookings;
  String get addedByRestaurant;
  String purpose(BookingDto booking) => booking.addedByRestaurant ? addedByRestaurant : occasion(booking.occasion);
  String get unanswered;
  String status(BookingStatus status);
  String guests(int count);
  String dishes(int count);
  String reason(String reason);
}
