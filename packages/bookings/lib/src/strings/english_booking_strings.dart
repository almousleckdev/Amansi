import '../booking_status.dart';
import '../occasion.dart';
import 'booking_strings.dart';

class EnglishBookingStrings extends BookingStrings {
  const EnglishBookingStrings();

  @override
  String get notTakingBookings => 'This restaurant does not take online bookings at the moment.';

  @override
  String get addedByRestaurant => 'Added by the restaurant';

  @override
  String get unanswered => 'Not answered';

  @override
  String occasion(Occasion occasion) => switch (occasion) {
    Occasion.dinner => 'Dinner',
    Occasion.lunch => 'Lunch',
    Occasion.birthday => 'Birthday',
    Occasion.anniversary => 'Anniversary',
    Occasion.business => 'Business',
    Occasion.other => 'Other',
  };

  @override
  String status(BookingStatus status) => switch (status) {
    BookingStatus.pending => 'Awaiting answer',
    BookingStatus.accepted => 'Accepted',
    BookingStatus.declined => 'Declined',
    BookingStatus.cancelled => 'Cancelled',
  };

  @override
  String guests(int count) => count == 1 ? '1 guest' : '$count guests';

  @override
  String dishes(int count) => count == 1 ? '1 dish' : '$count dishes';

  @override
  String reason(String reason) => 'Reason: $reason';

  @override
  String get languageCode => 'en';

  @override
  String dayAt(String day, String time) => '$day at $time';

  @override
  String tables(List<int> numbers) => '${numbers.length == 1 ? 'table' : 'tables'} ${numbers.join(', ')}';

  @override
  String until(String time) => 'until $time';

  @override
  String get dayLabel => 'Day';

  @override
  String get hourLabel => 'Time';

  @override
  String get tableLabel => 'Table';

  @override
  String get guestsLabel => 'Guests';

  @override
  String get doneLabel => 'OK';

  @override
  String get chooseHour => 'Choose a time';

  @override
  String get fullDay => 'Full that day';

  @override
  String get payOnSite => 'To pay at the restaurant';

  @override
  String atTables(List<int> numbers) => 'at ${tables(numbers)}';

  @override
  String get extrasTitle => 'For your party';

  @override
  String get offered => 'Free';

  @override
  String get placeLabel => 'Place';

  @override
  String get wholeAddress => 'The whole restaurant';

  @override
  String get pricePerPerson => 'Price per person';

  @override
  String validUntil(String moment) => 'Valid until $moment';
}
