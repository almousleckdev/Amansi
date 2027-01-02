import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';

import '../../money/data/report_period.dart';
import 'attendance_action.dart';
import 'booking_agenda.dart';
import 'booking_figures.dart';
import 'booking_view.dart';
import 'guest_booking.dart';
import 'table_choice.dart';
import 'vendor_booking.dart';

abstract interface class BookingRepository {
  Future<BookingFigures> figures(ReportPeriod period);

  Future<ApiPage<VendorBooking>> list(BookingView view, {required int page, required int size});

  Future<BookingAgenda> agenda(String locationId, DateTime day);

  Future<VendorBooking> find(String bookingId);

  Future<int> waitingCount();

  Future<void> accept(String bookingId, {List<String>? tableIds});

  Future<void> decline(String bookingId, String reason);

  Future<void> cancel(String bookingId, String reason);

  Future<List<TableChoice>> tableChoices(String bookingId);

  Future<List<SlotDto>> timesForClients(String locationId, DateTime day, int guests);

  Future<List<SlotDto>> freeTimes(String locationId, DateTime day, int guests);

  Future<List<TableChoice>> freeTables(String locationId, DateTime startsAt, int guests);

  Future<void> add(GuestBooking booking);

  Future<VendorBooking> moveTo(String bookingId, List<String> tableIds, {String? message});

  Future<VendorBooking> record(String bookingId, AttendanceAction action);
}
