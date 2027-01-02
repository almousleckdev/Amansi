import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/booking/data/table_watch.dart';
import 'package:user_app/features/booking/data/table_watch_request.dart';

void main() {
  const json = {
    'id': 'w-1',
    'locationId': 'loc-1',
    'businessName': 'Chez Fatou',
    'locationName': 'ACI 2000',
    'date': '2026-10-10',
    'partySize': 4,
    'from': '19:00:00',
    'until': '21:30:00',
    'openingAt': null,
  };

  test('a request is read with its hours', () {
    final watch = TableWatch.fromJson(json);

    expect((watch.from, watch.until, watch.openingAt), ('19:00', '21:30', null));
    expect(watch.isFor('loc-1', DateTime.utc(2026, 10, 10)), isTrue);
    expect(watch.isFor('loc-1', DateTime.utc(2026, 10, 11)), isFalse);
    expect(watch.isFor('loc-2', DateTime.utc(2026, 10, 10)), isFalse);
  });

  test('a table that opened is read', () {
    final watch = TableWatch.fromJson({...json, 'openingAt': '2026-10-10T20:00:00Z'});

    expect(watch.openingAt, DateTime.utc(2026, 10, 10, 20));
  });

  test('a request is written for the server', () {
    final request = TableWatchRequest(
      locationId: 'loc-1',
      day: DateTime.utc(2026, 10, 10),
      partySize: 4,
      from: '19:00',
      until: '21:00',
    );

    expect(request.toJson(), {
      'locationId': 'loc-1',
      'date': '2026-10-10',
      'partySize': 4,
      'from': '19:00',
      'until': '21:00',
    });
  });
}
