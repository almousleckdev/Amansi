import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:vendor_app/features/bookings/data/dining_table.dart';
import 'package:vendor_app/features/bookings/data/attendance.dart';
import 'package:vendor_app/features/bookings/data/attendance_action.dart';
import 'package:vendor_app/features/bookings/data/booking_client.dart';
import 'package:vendor_app/features/bookings/data/vendor_booking.dart';

import 'test_orders.dart';

BookingTable testTable(int number, {int seats = 4, String? area}) =>
    BookingTable(id: 'table-$number', number: number, seats: seats, area: area);

DiningTable testDiningTable(int number, {int seats = 4, String? area, bool active = true}) => DiningTable(
  table: testTable(number, seats: seats, area: area),
  active: active,
  link: 'https://naddinaexpress.com/t/code$number',
);

VendorBooking testBooking(
  String id, {
  BookingStatus status = BookingStatus.pending,
  Duration startsIn = const Duration(days: 1),
  int guests = 4,
  Occasion occasion = Occasion.birthday,
  String? note,
  String? reason,
  bool withDishes = false,
  String? client,
  int earlierVisits = 0,
  List<BookingTable> tables = const [],
  Attendance? attendance,
  DateTime? leftAt,
  List<AttendanceAction> actions = const [],
  bool addedByRestaurant = false,
  bool confirmed = false,
}) => VendorBooking(
  client: client == null ? null : BookingClient(name: client, earlierVisits: earlierVisits),
  attendance: attendance,
  leftAt: leftAt,
  attendanceActions: actions,
  booking: BookingDto(
    id: id,
    locationId: 'badala',
    locationName: 'Badala',
    businessDisplayName: 'Chez Awa',
    startsAt: noon.add(startsIn),
    endsAt: noon.add(startsIn + const Duration(hours: 2)),
    tables: tables,
    partySize: guests,
    occasion: occasion,
    note: note,
    contactPhone: '+22370000001',
    addedByRestaurant: addedByRestaurant,
    confirmedByCustomer: confirmed,
    status: status,
    reason: reason,
    items: [
      if (withDishes)
        BookingItemDto(
          productId: 'riz',
          productName: 'Riz au gras',
          optionIds: const ['sauce'],
          optionNames: const ['Sauce à part'],
          quantity: 2,
          unitPrice: cfa(2500),
          lineTotal: cfa(5000),
        ),
    ],
    estimatedTotal: cfa(withDishes ? 5000 : 0),
    createdAt: noon,
  ),
);
