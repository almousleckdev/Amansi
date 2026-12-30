import 'package:amansi_bookings/amansi_bookings.dart';

import '../../../core/state/api_page.dart';
import 'booking_view.dart';

abstract interface class BookingRepository {
  Future<ApiPage<BookingDto>> list(BookingView view, {required int page, required int size});

  Future<int> waitingCount();

  Future<void> accept(String bookingId);

  Future<void> decline(String bookingId, String reason);

  Future<void> cancel(String bookingId, String reason);
}
