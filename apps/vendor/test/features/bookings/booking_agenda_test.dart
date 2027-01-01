import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/bookings/data/attendance.dart';
import 'package:vendor_app/features/bookings/data/booking_agenda.dart';
import 'package:vendor_app/features/bookings/data/vendor_booking.dart';

import '../../support/test_bookings.dart';
import '../../support/test_orders.dart';

void main() {
  VendorBooking at(int minutes, int guests, {Attendance? attendance, DateTime? leftAt}) => testBooking(
    'b$minutes$guests',
    status: BookingStatus.accepted,
    startsIn: Duration(minutes: minutes),
    guests: guests,
    attendance: attendance,
    leftAt: leftAt,
  );

  BookingAgenda agendaOf(List<VendorBooking> bookings) =>
      BookingAgenda(date: noon, seats: 40, tables: 3, bookedDays: const {}, bookings: bookings);

  List<(int, int)> loadOf(List<VendorBooking> bookings) => [
    for (final hour in agendaOf(bookings).hours) (hour.startsAt.hour, hour.guests),
  ];

  test('each hour counts the most guests present at one moment', () {
    expect(loadOf([at(0, 4), at(90, 6)]), [(12, 4), (13, 10), (14, 6), (15, 6)]);
  });

  test('guests who follow each other at a table are not added up', () {
    expect(loadOf([at(0, 4), at(120, 4)]), [(12, 4), (13, 4), (14, 4), (15, 4)]);
  });

  test('absent guests and freed tables do not count', () {
    expect(
      loadOf([
        at(0, 4, attendance: Attendance.noShow),
        at(0, 2, attendance: Attendance.arrived, leftAt: noon.add(const Duration(hours: 1))),
      ]),
      [(12, 2), (13, 0)],
    );
  });

  test('a day without bookings has no hours', () => expect(loadOf([]), isEmpty));

  test('the evening starts at 17:00', () {
    final agenda = agendaOf([at(0, 2), at(299, 3), at(300, 4)]);

    expect(agenda.midday.map((entry) => entry.booking.partySize), [2, 3]);
    expect(agenda.evening.map((entry) => entry.booking.partySize), [4]);
    expect(agenda.guests, 9);
  });

  test('a table kept twice counts once, and a freed table is free again', () {
    VendorBooking seated(int table, {DateTime? leftAt}) =>
        testBooking('b$table', status: BookingStatus.accepted, tables: [testTable(table)], leftAt: leftAt);

    expect(agendaOf([seated(1), seated(1), seated(2, leftAt: noon)]).freeTables, 2);
  });
}
