import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/bookings/data/api_booking_repository.dart';
import 'package:vendor_app/features/bookings/data/booking_view.dart';

void main() {
  late RecordingHttpAdapter server;
  late ApiBookingRepository bookings;

  final json = {
    'id': 'b1',
    'locationId': 'l1',
    'locationName': 'Badala',
    'businessDisplayName': 'Chez Awa',
    'startsAt': '2026-12-31T19:00:00Z',
    'partySize': 4,
    'occasion': 'DINNER',
    'note': null,
    'contactPhone': '+22370000001',
    'status': 'ACCEPTED',
    'reason': null,
    'items': <Object>[],
    'estimatedTotal': {'amountMinorUnits': 0, 'currency': 'XOF'},
    'createdAt': '2026-12-29T12:00:00Z',
  };

  setUp(() {
    server = RecordingHttpAdapter();
    bookings = ApiBookingRepository(server.client);
  });

  test('a list asks for one view and says when there is more', () async {
    server.nextResponse = {
      'items': [json],
      'page': 0,
      'size': 1,
      'total': 2,
    };
    final page = await bookings.list(BookingView.upcoming, page: 0, size: 1);

    expect(server.path, '/api/v1/vendor/bookings');
    expect(server.queryParameters, {'view': 'UPCOMING', 'page': 0, 'size': 1});
    expect(page.items.single.status, BookingStatus.accepted);
    expect(page.hasMore, isTrue);
  });

  test('the waiting requests are counted', () async {
    server.nextResponse = {'REQUESTS': 3, 'UPCOMING': 1, 'HISTORY': 9};

    expect(await bookings.waitingCount(), 3);
    expect(server.path, '/api/v1/vendor/bookings/counts');
  });

  test('each answer goes to its own address, a refusal with its reason', () async {
    server.nextResponse = json;
    await bookings.accept('b1');
    await bookings.decline('b1', 'Complet');
    await bookings.cancel('b1', 'Fermeture');

    expect(server.requests.map((request) => '${request.method} ${request.path}'), [
      'POST /api/v1/vendor/bookings/b1/accept',
      'POST /api/v1/vendor/bookings/b1/decline',
      'POST /api/v1/vendor/bookings/b1/cancel',
    ]);
    expect(server.requests.skip(1).map((request) => request.body), [
      {'reason': 'Complet'},
      {'reason': 'Fermeture'},
    ]);
  });
}
