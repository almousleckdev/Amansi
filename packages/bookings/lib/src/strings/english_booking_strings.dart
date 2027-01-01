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
}
