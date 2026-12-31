import 'package:amansi_bookings/amansi_bookings.dart';

import 'attendance.dart';
import 'attendance_action.dart';
import 'booking_client.dart';
import 'booking_table.dart';

class VendorBooking {
  const VendorBooking({
    required this.booking,
    required this.endsAt,
    this.tables = const [],
    this.attendance,
    this.leftAt,
    this.client,
    this.attendanceActions = const [],
  });

  factory VendorBooking.fromJson(Map<String, dynamic> json) => VendorBooking(
    booking: BookingDto.fromJson(json),
    endsAt: DateTime.parse(json['endsAt'] as String),
    tables: [for (final table in json['tables'] as List<dynamic>) BookingTable.fromJson(table as Map<String, dynamic>)],
    attendance: Attendance.tryParse(json['attendance'] as String?),
    leftAt: switch (json['leftAt']) {
      final String moment => DateTime.parse(moment),
      _ => null,
    },
    client: switch (json['customer']) {
      final Map<String, dynamic> customer => BookingClient.fromJson(customer),
      _ => null,
    },
    attendanceActions: AttendanceAction.listFromJson(json['attendanceActions'] as List<dynamic>),
  );

  final BookingDto booking;
  final DateTime endsAt;
  final List<BookingTable> tables;
  final Attendance? attendance;
  final DateTime? leftAt;
  final BookingClient? client;
  final List<AttendanceAction> attendanceActions;

  String get id => booking.id;

  bool get detailsErased => booking.addedByRestaurant && client?.name == null;

  bool get isAccepted => booking.status == BookingStatus.accepted;

  bool get keepsItsTable => attendance != Attendance.noShow && leftAt == null;

  bool isExpectedAt(DateTime now) => booking.isOpenAt(now) && attendance == null;

  bool mayChangeTableAt(DateTime now) =>
      booking.isOpenAt(now) || (isAccepted && keepsItsTable && attendanceActions.isNotEmpty);

  bool isSeatedAt(DateTime moment) =>
      attendance != Attendance.noShow && !booking.startsAt.isAfter(moment) && (leftAt ?? endsAt).isAfter(moment);
}
