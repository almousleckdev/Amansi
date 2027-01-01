import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_bookings/src/strings/french_booking_strings.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _bookingJson({String status = 'PENDING', String? reason}) => {
  'id': 'b-1',
  'locationId': 'loc-1',
  'locationName': 'ACI 2000',
  'businessDisplayName': 'Chez Fatou',
  'startsAt': '2026-10-10T19:00:00Z',
  'partySize': 4,
  'occasion': 'BIRTHDAY',
  'note': 'Un gâteau',
  'contactPhone': '+22370000001',
  'status': status,
  'reason': reason,
  'items': [
    {
      'productId': 'p-1',
      'productName': 'Poulet braisé',
      'imageUrl': 'https://img.test/poulet.png',
      'options': [
        {'id': 'o-1', 'name': 'Large'},
      ],
      'quantity': 2,
      'unitPrice': {'amountMinorUnits': 4500, 'currency': 'XOF'},
      'lineTotal': {'amountMinorUnits': 9000, 'currency': 'XOF'},
    },
  ],
  'estimatedTotal': {'amountMinorUnits': 9000, 'currency': 'XOF'},
  'respondedAt': null,
  'createdAt': '2026-10-04T10:00:00Z',
};

void main() {
  test('knows when nobody answered, also from a server that does not say it', () {
    expect(BookingDto.fromJson(_bookingJson(status: 'DECLINED')).unanswered, isFalse);
    expect(BookingDto.fromJson({..._bookingJson(status: 'DECLINED'), 'unanswered': true}).unanswered, isTrue);
  });

  test('parses a booking with its dishes and total', () {
    final booking = BookingDto.fromJson(_bookingJson());

    expect(booking.id, 'b-1');
    expect(booking.locationName, 'ACI 2000');
    expect(booking.businessDisplayName, 'Chez Fatou');
    expect(booking.startsAt, DateTime.parse('2026-10-10T19:00:00Z'));
    expect(booking.partySize, 4);
    expect(booking.occasion, Occasion.birthday);
    expect(booking.note, 'Un gâteau');
    expect(booking.contactPhone, '+22370000001');
    expect(booking.status, BookingStatus.pending);
    expect(booking.reason, isNull);
    expect(booking.items.single.productName, 'Poulet braisé');
    expect(booking.items.single.productId, 'p-1');
    expect(booking.items.single.imageUrl, 'https://img.test/poulet.png');
    expect(booking.items.single.optionIds, ['o-1']);
    expect(booking.items.single.optionNames, ['Large']);
    expect(booking.items.single.quantity, 2);
    expect(booking.items.single.lineTotal.amountMinorUnits, 9000);
    expect(booking.estimatedTotal.amountMinorUnits, 9000);
  });

  test('knows the table given, when it changed and when the visit ends', () {
    final booking = BookingDto.fromJson({
      ..._bookingJson(status: 'ACCEPTED'),
      'endsAt': '2026-10-10T21:00:00Z',
      'tableChangedAt': '2026-10-09T10:00:00Z',
      'tables': [
        {'id': 't-8', 'number': 8, 'seats': 2, 'area': 'Terrasse'},
      ],
    });

    expect(booking.tables.names(const FrenchBookingStrings()), 'table 8');
    expect(booking.tables.areas, 'Terrasse');
    expect(booking.tables.seats, 2);
    expect(booking.tableChangedAt, DateTime.utc(2026, 10, 9, 10));
    expect(booking.isComingAt(DateTime.utc(2026, 10, 10, 20)), isTrue);
    expect(booking.isComingAt(DateTime.utc(2026, 10, 10, 21)), isFalse);
  });

  test('a booking without a table yet says nothing about one', () {
    final booking = BookingDto.fromJson(_bookingJson());

    expect(booking.tables, isEmpty);
    expect(booking.tableChangedAt, isNull);
  });

  test('parses every status and keeps a decline reason', () {
    expect(BookingDto.fromJson(_bookingJson(status: 'ACCEPTED')).status, BookingStatus.accepted);
    final declined = BookingDto.fromJson(_bookingJson(status: 'DECLINED', reason: 'Complet'));
    expect(declined.status, BookingStatus.declined);
    expect(declined.reason, 'Complet');
    expect(BookingDto.fromJson(_bookingJson(status: 'CANCELLED')).status, BookingStatus.cancelled);
  });

  test('only a pending or accepted booking is still open', () {
    expect(BookingStatus.pending.isOpen, isTrue);
    expect(BookingStatus.accepted.isOpen, isTrue);
    expect(BookingStatus.declined.isOpen, isFalse);
    expect(BookingStatus.cancelled.isOpen, isFalse);
  });

  test('a booking can only be answered or changed before its time', () {
    final startsAt = DateTime.utc(2026, 10, 10, 19);
    final booking = BookingDto.fromJson(_bookingJson());

    expect(booking.isOpenAt(startsAt.subtract(const Duration(minutes: 1))), isTrue);
    expect(booking.isOpenAt(startsAt), isFalse);
    expect(
      BookingDto.fromJson(_bookingJson(status: 'DECLINED')).isOpenAt(startsAt.subtract(const Duration(days: 1))),
      isFalse,
    );
  });

  test('the dish count adds the quantities', () => expect(BookingDto.fromJson(_bookingJson()).dishCount, 2));

  test('every occasion has the value the backend expects', () {
    expect(Occasion.values.map((occasion) => occasion.apiValue), [
      'DINNER',
      'LUNCH',
      'BIRTHDAY',
      'ANNIVERSARY',
      'BUSINESS',
      'OTHER',
    ]);
  });
}
