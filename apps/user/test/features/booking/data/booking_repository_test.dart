import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/booking/data/booking_repository.dart';
import 'package:user_app/features/booking/data/new_booking_item.dart';
import 'package:user_app/features/booking/data/booking_details.dart';
import 'package:user_app/features/booking/data/new_booking_request.dart';

Map<String, dynamic> _booking() => {
  'id': 'b-1',
  'locationId': 'loc-1',
  'locationName': 'ACI 2000',
  'businessDisplayName': 'Chez Fatou',
  'startsAt': '2026-10-10T19:00:00Z',
  'partySize': 4,
  'occasion': 'DINNER',
  'note': null,
  'contactPhone': '+22370000001',
  'status': 'PENDING',
  'reason': null,
  'items': [],
  'estimatedTotal': {'amountMinorUnits': 0, 'currency': 'XOF'},
  'respondedAt': null,
  'createdAt': '2026-10-04T10:00:00Z',
};

const _details = BookingDetails(
  date: '2026-10-10',
  time: '19:00',
  partySize: 4,
  occasion: Occasion.dinner,
  contactPhone: '+22370000001',
  items: [],
);

void main() {
  late RecordingHttpAdapter adapter;
  late BookingRepository repository;

  setUp(() {
    adapter = RecordingHttpAdapter();
    repository = BookingRepository(adapter.client);
  });

  test('asks for the slots of a day for a party size', () async {
    adapter.nextResponse = [
      {'startsAt': '2026-10-10T19:00:00Z', 'available': true, 'remainingSeats': 10},
    ];

    final slots = await repository.fetchSlots('loc-1', DateTime(2026, 10, 10), 4);

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/customer/storefront/locations/loc-1/booking-slots');
    expect(adapter.queryParameters, {'date': '2026-10-10', 'partySize': 4});
    expect(slots.single.available, isTrue);
  });

  test('sends a request and returns the pending booking', () async {
    adapter.nextResponse = _booking();
    adapter.statusCode = 201;
    const request = NewBookingRequest(locationId: 'loc-1', details: _details);

    final booking = await repository.create(request);

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/bookings');
    expect(adapter.body, request.toJson());
    expect(booking.status, BookingStatus.pending);
  });

  test('lists the bookings of one restaurant location', () async {
    adapter.nextResponse = {
      'items': [_booking()],
      'page': 0,
      'size': 20,
      'total': 1,
    };

    final bookings = await repository.list('loc-1');

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/customer/bookings');
    expect(adapter.queryParameters, {'locationId': 'loc-1', 'page': 0, 'size': 20});
    expect(bookings.single.id, 'b-1');
  });

  test('cancels a booking and sends the reason', () async {
    adapter.nextResponse = {..._booking(), 'status': 'CANCELLED'};

    final booking = await repository.cancel('b-1', 'Un imprévu');

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/bookings/b-1/cancel');
    expect(adapter.body, {'reason': 'Un imprévu'});
    expect(booking.status, BookingStatus.cancelled);
  });

  test('changes a booking with the same details as a new request, without the location', () async {
    adapter.nextResponse = _booking();
    const details = BookingDetails(
      date: '2026-10-11',
      time: '20:00',
      partySize: 6,
      occasion: Occasion.anniversary,
      note: 'Près de la fenêtre',
      contactPhone: '+22370000002',
      items: [
        NewBookingItem(productId: 'p-1', optionIds: ['o-1'], quantity: 2),
      ],
    );

    final booking = await repository.revise('b-1', details);

    expect(adapter.method, 'PUT');
    expect(adapter.path, '/api/v1/customer/bookings/b-1');
    expect(adapter.body, {
      'date': '2026-10-11',
      'time': '20:00',
      'partySize': 6,
      'occasion': 'ANNIVERSARY',
      'note': 'Près de la fenêtre',
      'contactPhone': '+22370000002',
      'items': [
        {
          'productId': 'p-1',
          'optionIds': ['o-1'],
          'quantity': 2,
        },
      ],
    });
    expect(booking.id, 'b-1');
  });

  test('asks for the slots while ignoring the booking being changed', () async {
    adapter.nextResponse = [];

    await repository.fetchSlots('loc-1', DateTime(2026, 10, 10), 4, excludingBookingId: 'b-1');

    expect(adapter.queryParameters, {'date': '2026-10-10', 'partySize': 4, 'excludingBookingId': 'b-1'});
  });

  test('a new request carries its location beside the booking details', () {
    const request = NewBookingRequest(locationId: 'loc-1', details: _details);

    expect(request.toJson(), {
      'locationId': 'loc-1',
      'date': '2026-10-10',
      'time': '19:00',
      'partySize': 4,
      'occasion': 'DINNER',
      'contactPhone': '+22370000001',
      'items': [],
    });
  });

  test('surfaces the reason code the backend gives for a refusal', () async {
    adapter.statusCode = 422;
    adapter.nextResponse = {'status': 422, 'detail': 'this time slot is full', 'code': 'BOOKING_SLOT_FULL'};
    const request = NewBookingRequest(locationId: 'loc-1', details: _details);

    expect(
      () => repository.create(request),
      throwsA(isA<ApiException>().having((error) => error.code, 'code', 'BOOKING_SLOT_FULL')),
    );
  });

  test('deletes a booking', () async {
    adapter.statusCode = 204;
    adapter.nextResponse = null;

    await repository.delete('b-1');

    expect(adapter.method, 'DELETE');
    expect(adapter.path, '/api/v1/customer/bookings/b-1');
  });

  test('a booking is read and confirmed on its own address', () async {
    adapter.nextResponse = {..._booking(), 'confirmedByCustomer': true};

    expect((await repository.find('b-1')).id, 'b-1');
    expect((adapter.method, adapter.path), ('GET', '/api/v1/customer/bookings/b-1'));
    expect((await repository.confirm('b-1')).confirmedByCustomer, isTrue);
    expect((adapter.method, adapter.path), ('POST', '/api/v1/customer/bookings/b-1/confirm'));
  });

  test('the reminders are read and changed', () async {
    adapter.nextResponse = {'enabled': false};

    expect(await repository.remindersEnabled(), isFalse);
    expect(await repository.changeReminders(enabled: false), isFalse);
    expect((adapter.method, adapter.path), ('PUT', '/api/v1/customer/booking-reminders'));
    expect(adapter.body, {'enabled': false});
  });
}
