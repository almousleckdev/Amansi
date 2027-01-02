import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:vendor_app/features/bookings/data/attendance.dart';
import 'package:vendor_app/features/bookings/data/attendance_action.dart';
import 'package:vendor_app/features/bookings/data/booking_agenda.dart';
import 'package:vendor_app/features/bookings/data/booking_figures.dart';
import 'package:vendor_app/features/bookings/data/booking_repository.dart';
import 'package:vendor_app/features/bookings/data/booking_view.dart';
import 'package:vendor_app/features/bookings/data/guest_booking.dart';
import 'package:vendor_app/features/bookings/data/table_choice.dart';
import 'package:vendor_app/features/bookings/data/vendor_booking.dart';
import 'package:vendor_app/features/money/data/report_period.dart';

import 'test_bookings.dart';
import 'test_orders.dart';

class FakeBookingRepository implements BookingRepository {
  BookingFigures bookingFigures = const BookingFigures(
    people: 214,
    arrived: 58,
    cancelled: 9,
    missed: 4,
    peopleByWeekday: [12, 18, 22, 25, 41, 62, 34],
    roomFilledPercent: 62,
  );

  @override
  Future<BookingFigures> figures(ReportPeriod period) async => bookingFigures;

  List<VendorBooking> bookings = [];
  List<TableChoice> choices = [];
  ApiException? listFailure;
  ApiException? actionFailure;
  List<SlotDto> times = [];
  final List<String> timesAsked = [];
  List<SlotDto> clientTimes = [];
  final List<String> clientTimesAsked = [];
  final List<Map<String, dynamic>> added = [];
  final List<String> actions = [];
  final List<String> agendas = [];
  int lists = 0;
  int waiting = 0;

  BookingView? _viewOf(VendorBooking entry) => switch (entry.booking.status) {
    BookingStatus.pending when entry.booking.isOpenAt(noon) => BookingView.requests,
    BookingStatus.accepted when entry.booking.isOpenAt(noon) => null,
    _ => BookingView.history,
  };

  List<VendorBooking> _in(BookingView view) => bookings.where((entry) => _viewOf(entry) == view).toList();

  @override
  Future<ApiPage<VendorBooking>> list(BookingView view, {required int page, required int size}) async {
    lists++;
    if (listFailure case final failure?) throw failure;
    final found = _in(view);
    return ApiPage(items: found.skip(page * size).take(size).toList(), page: page, size: size, total: found.length);
  }

  @override
  Future<BookingAgenda> agenda(String locationId, DateTime day) async {
    if (listFailure case final failure?) throw failure;
    agendas.add('$locationId ${formatOperatingDate(day)}');
    final accepted = bookings.where((entry) => entry.isAccepted);
    DateTime dayOf(VendorBooking entry) {
      final start = entry.booking.startsAt.toUtc();
      return DateTime.utc(start.year, start.month, start.day);
    }

    return BookingAgenda(
      date: day,
      seats: 40,
      tables: 10,
      waiting: waiting,
      bookedDays: accepted.map(dayOf).toSet(),
      bookings: accepted.where((entry) => dayOf(entry) == day).toList(),
    );
  }

  @override
  Future<VendorBooking> find(String bookingId) async => bookings.firstWhere((entry) => entry.id == bookingId);

  @override
  Future<int> waitingCount() async {
    if (listFailure case final failure?) throw failure;
    return _in(BookingView.requests).length;
  }

  VendorBooking _change(String action, String id, VendorBooking Function(VendorBooking known) apply) {
    if (actionFailure case final failure?) throw failure;
    actions.add(action);
    bookings = [for (final entry in bookings) entry.id == id ? apply(entry) : entry];
    return bookings.firstWhere((entry) => entry.id == id);
  }

  VendorBooking _copy(
    VendorBooking entry, {
    BookingStatus? status,
    String? reason,
    List<BookingTable>? tables,
    Attendance? attendance,
    DateTime? leftAt,
    List<AttendanceAction> attendanceActions = const [],
  }) {
    final booking = entry.booking;
    return VendorBooking(
      client: entry.client,
      attendance: attendance,
      leftAt: leftAt,
      attendanceActions: attendanceActions,
      booking: BookingDto(
        id: booking.id,
        locationId: booking.locationId,
        locationName: booking.locationName,
        businessDisplayName: booking.businessDisplayName,
        startsAt: booking.startsAt,
        endsAt: booking.endsAt,
        tables: tables ?? booking.tables,
        partySize: booking.partySize,
        occasion: booking.occasion,
        contactPhone: booking.contactPhone,
        addedByRestaurant: booking.addedByRestaurant,
        status: status ?? booking.status,
        reason: reason,
        items: booking.items,
        estimatedTotal: booking.estimatedTotal,
        createdAt: booking.createdAt,
      ),
    );
  }

  @override
  Future<void> accept(String bookingId, {List<String>? tableIds}) async => _change(
    ['accept', bookingId, ...?tableIds].join(' '),
    bookingId,
    (known) => _copy(known, status: BookingStatus.accepted),
  );

  @override
  Future<void> decline(String bookingId, String reason) async => _change(
    'decline $bookingId $reason',
    bookingId,
    (known) => _copy(known, status: BookingStatus.declined, reason: reason),
  );

  @override
  Future<void> cancel(String bookingId, String reason) async => _change(
    'cancel $bookingId $reason',
    bookingId,
    (known) => _copy(known, status: BookingStatus.cancelled, reason: reason),
  );

  @override
  Future<List<TableChoice>> tableChoices(String bookingId) async => choices;

  @override
  Future<List<SlotDto>> timesForClients(String locationId, DateTime day, int guests) async {
    clientTimesAsked.add('$locationId ${formatOperatingDate(day)} $guests');
    return clientTimes;
  }

  @override
  Future<List<SlotDto>> freeTimes(String locationId, DateTime day, int guests) async {
    if (listFailure case final failure?) throw failure;
    timesAsked.add('$locationId ${formatOperatingDate(day)} $guests');
    return [
      for (final slot in times)
        if (operatingTime(slot.startsAt).day == day.day) slot,
    ];
  }

  @override
  Future<List<TableChoice>> freeTables(String locationId, DateTime startsAt, int guests) async => choices;

  @override
  Future<void> add(GuestBooking booking) async {
    added.add(booking.toJson());
    if (actionFailure case final failure?) throw failure;
    bookings = [
      ...bookings,
      testBooking(
        booking.requestId,
        status: BookingStatus.accepted,
        startsIn: booking.startsAt.difference(noon),
        guests: booking.guests,
        client: booking.name,
        addedByRestaurant: true,
      ),
    ];
  }

  @override
  Future<VendorBooking> moveTo(String bookingId, List<String> tableIds, {String? message}) async => _change(
    ['move', bookingId, ...tableIds, ?message].join(' '),
    bookingId,
    (known) => _copy(
      known,
      tables: [
        for (final choice in choices)
          if (tableIds.contains(choice.table.id)) choice.table,
      ],
    ),
  );

  @override
  Future<VendorBooking> record(String bookingId, AttendanceAction action) async => _change(
    '${action.name} $bookingId',
    bookingId,
    (known) => switch (action) {
      AttendanceAction.arrived => _copy(
        known,
        attendance: Attendance.arrived,
        attendanceActions: const [AttendanceAction.left, AttendanceAction.clear],
      ),
      AttendanceAction.noShow => _copy(
        known,
        attendance: Attendance.noShow,
        attendanceActions: const [AttendanceAction.arrived, AttendanceAction.clear],
      ),
      AttendanceAction.left => _copy(
        known,
        attendance: Attendance.arrived,
        leftAt: noon,
        attendanceActions: const [AttendanceAction.clear],
      ),
      AttendanceAction.clear => _copy(
        known,
        attendanceActions: const [AttendanceAction.arrived, AttendanceAction.noShow],
      ),
    },
  );
}
