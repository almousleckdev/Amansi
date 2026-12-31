import '../../../core/state/api_page.dart';
import 'attendance_action.dart';
import 'booking_agenda.dart';
import 'booking_view.dart';
import 'table_choice.dart';
import 'vendor_booking.dart';

abstract interface class BookingRepository {
  Future<ApiPage<VendorBooking>> list(BookingView view, {required int page, required int size});

  Future<BookingAgenda> agenda(String locationId, DateTime day);

  Future<int> waitingCount();

  Future<void> accept(String bookingId, {List<String>? tableIds});

  Future<void> decline(String bookingId, String reason);

  Future<void> cancel(String bookingId, String reason);

  Future<List<TableChoice>> tableChoices(String bookingId);

  Future<VendorBooking> moveTo(String bookingId, List<String> tableIds);

  Future<VendorBooking> record(String bookingId, AttendanceAction action);
}
