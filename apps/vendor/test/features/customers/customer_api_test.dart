import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/customers/data/api_customer_repository.dart';

void main() {
  late RecordingHttpAdapter server;
  late ApiCustomerRepository customers;

  setUp(() {
    server = RecordingHttpAdapter();
    customers = ApiCustomerRepository(server.client);
  });

  test('asks for the regulars page by page', () async {
    server.nextResponse = {
      'items': [
        {'id': 'a', 'firstName': 'Awa', 'visits': 14, 'lastVisitAt': '2027-01-01T20:00:00Z', 'giftReady': true},
      ],
      'page': 1,
      'size': 20,
      'total': 21,
    };
    final page = await customers.list(regularsOnly: true, page: 1, size: 20);
    final awa = page.items.single;

    expect(server.path, '/api/v1/vendor/customers');
    expect(server.queryParameters, {'regularsOnly': true, 'page': 1, 'size': 20});
    expect((awa.firstName, awa.avatarUrl, awa.visits, awa.giftReady), ('Awa', null, 14, true));
    expect(page.total, 21);
  });

  test('a customer without a name, a favourite dish or a card can be read', () async {
    server.nextResponse = {
      'id': 'a',
      'deliveries': 2,
      'tableVisits': 1,
      'lastVisitAt': '2027-01-01T20:00:00Z',
      'missedBookings': 0,
      'giftReady': false,
      'card': null,
    };
    final details = await customers.details('a');

    expect(server.path, '/api/v1/vendor/customers/a');
    expect((details.firstName, details.favouriteDish, details.card), (null, null, null));
    expect((details.deliveries, details.tableVisits), (2, 1));
  });
}
