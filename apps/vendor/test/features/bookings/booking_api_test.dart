import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/bookings/data/api_booking_repository.dart';
import 'package:vendor_app/features/bookings/data/attendance.dart';
import 'package:vendor_app/features/bookings/data/attendance_action.dart';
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
    'endsAt': '2026-12-31T21:00:00Z',
    'tables': [
      {'id': 't5', 'number': 5, 'seats': 4, 'area': 'Terrasse'},
    ],
    'attendance': 'ARRIVED',
    'attendanceMarkedAt': '2026-12-31T19:05:00Z',
    'leftAt': null,
    'customer': {'name': 'Aminata Diallo', 'avatarUrl': null},
    'attendanceActions': ['LEFT', 'CLEAR'],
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
    final page = await bookings.list(BookingView.history, page: 0, size: 1);

    expect(server.path, '/api/v1/vendor/bookings');
    expect(server.queryParameters, {'view': 'HISTORY', 'page': 0, 'size': 1});
    expect(page.items.single.booking.status, BookingStatus.accepted);
    expect(page.hasMore, isTrue);
  });

  test('free times and tables are asked for one day, time and number of guests', () async {
    server.nextResponse = [
      {'startsAt': '2026-12-31T19:30:00Z', 'available': true, 'remainingSeats': 6},
    ];
    final times = await bookings.freeTimes('l1', DateTime.utc(2026, 12, 31), 2);
    expect(server.path, '/api/v1/vendor/bookings/free-times');
    expect(server.queryParameters, {'locationId': 'l1', 'date': '2026-12-31', 'partySize': 2});

    server.nextResponse = [
      {'id': 't5', 'number': 5, 'seats': 4, 'area': null, 'free': true, 'proposed': true},
    ];
    final tables = await bookings.freeTables('l1', times.single.startsAt, 2);
    expect(server.path, '/api/v1/vendor/bookings/free-tables');
    expect(server.queryParameters, {'locationId': 'l1', 'date': '2026-12-31', 'time': '19:30', 'partySize': 2});
    expect(tables.single.proposed, isTrue);
  });

  test('the times customers see are read where the customer app reads them', () async {
    server.nextResponse = [
      {'startsAt': '2026-12-31T19:30:00Z', 'available': true, 'remainingSeats': 6},
    ];
    final times = await bookings.timesForClients('l1', DateTime.utc(2026, 12, 31), 2);

    expect(server.path, '/api/v1/customer/storefront/locations/l1/booking-slots');
    expect(server.queryParameters, {'date': '2026-12-31', 'partySize': 2});
    expect(times, hasLength(1));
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

  test('a day is read with its places, its tables and what can be recorded', () async {
    server.nextResponse = {
      'date': '2026-12-31',
      'seats': 40,
      'tables': 9,
      'bookedDays': ['2026-12-31', '2027-01-02'],
      'bookings': [json],
    };
    final agenda = await bookings.agenda('l1', DateTime.utc(2026, 12, 31));

    expect(server.path, '/api/v1/vendor/bookings/agenda');
    expect(server.queryParameters, {'locationId': 'l1', 'date': '2026-12-31'});
    expect(agenda.bookedDays, {DateTime.utc(2026, 12, 31), DateTime.utc(2027, 1, 2)});
    expect(agenda.tables, 9);
    final entry = agenda.bookings.single;
    expect(
      (entry.client?.name, entry.tables.single.number, entry.attendance),
      ('Aminata Diallo', 5, Attendance.arrived),
    );
    expect(entry.attendanceActions, [AttendanceAction.left, AttendanceAction.clear]);
  });

  test('tables are chosen when accepting and can be changed later', () async {
    server.nextResponse = json;
    await bookings.accept('b1', tableIds: ['t5']);
    expect((server.method, server.path), ('POST', '/api/v1/vendor/bookings/b1/accept'));
    expect(server.body, {
      'tableIds': ['t5'],
    });

    expect((await bookings.moveTo('b1', ['t5'])).tables.single.id, 't5');
    expect((server.method, server.path), ('PUT', '/api/v1/vendor/bookings/b1/tables'));
    expect(server.body, {
      'tableIds': ['t5'],
    });
    await bookings.moveTo('b1', ['t5'], message: 'Plus au calme');
    expect(server.body, {
      'tableIds': ['t5'],
      'message': 'Plus au calme',
    });
    expect((await bookings.find('b1')).id, 'b1');
    expect((server.method, server.path), ('GET', '/api/v1/vendor/bookings/b1'));

    server.nextResponse = [
      {'id': 't5', 'number': 5, 'seats': 4, 'area': null, 'free': false, 'proposed': true},
    ];
    final choice = (await bookings.tableChoices('b1')).single;
    expect((choice.table.number, choice.free, choice.proposed), (5, false, true));
  });

  test('each attendance action has its own address', () async {
    server.nextResponse = json;
    for (final action in AttendanceAction.values) {
      await bookings.record('b1', action);
    }

    expect(server.requests.map((request) => '${request.method} ${request.path}'), [
      'POST /api/v1/vendor/bookings/b1/arrived',
      'POST /api/v1/vendor/bookings/b1/no-show',
      'POST /api/v1/vendor/bookings/b1/left',
      'DELETE /api/v1/vendor/bookings/b1/attendance',
    ]);
  });
}
