import '../../restaurant/data/restaurant_location.dart';
import 'booking_setup.dart';

enum BookingReadiness {
  open,
  noHours,
  noTables,
  switchedOff;

  factory BookingReadiness.of(RestaurantLocation location, BookingSetup setup) {
    if (!location.hasOpeningHours) return noHours;
    final hasTables = setup.tables.isEmpty ? location.bookingSeats > 0 : setup.tablesInUse > 0;
    if (!hasTables) return noTables;
    return setup.settings.acceptsBookings ? open : switchedOff;
  }
}
