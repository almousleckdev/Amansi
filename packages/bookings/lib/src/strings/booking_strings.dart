import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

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
  String get languageCode;
  String dayAt(String day, String time);
  String tables(List<int> numbers);
  String atTables(List<int> numbers);
  String until(String time);
  String get dayLabel;
  String get hourLabel;
  String get tableLabel;
  String get guestsLabel;
  String get doneLabel;
  String get chooseHour;
  String get fullDay;
  String wholeDay(DateTime day) =>
      toBeginningOfSentenceCase(DateFormat.MMMMEEEEd(languageCode).format(day), languageCode);
  String get payOnSite;
  String get extrasTitle;
  String get offered;
  String extraPrice(MoneyDto price) => price.amountMinorUnits == 0 ? offered : price.format(languageCode);
  String get placeLabel;
  String get wholeAddress;
  String get pricePerPerson;
  String validUntil(String moment);
  String monthOf(DateTime startsAt) => DateFormat.MMMM(languageCode).format(operatingTime(startsAt));
  String dayOf(DateTime startsAt) =>
      toBeginningOfSentenceCase(DateFormat('E d', languageCode).format(operatingTime(startsAt)), languageCode);
  String moment(DateTime startsAt) => dayAt(
    toBeginningOfSentenceCase(DateFormat.EEEE(languageCode).format(operatingTime(startsAt)), languageCode),
    formatOperatingTime(startsAt),
  );
}
