import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/orders/data/api_order_repository.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';

void main() {
  late RecordingHttpAdapter server;

  setUp(() => server = RecordingHttpAdapter());

  Map<String, dynamic> money(int amount) => {'amountMinorUnits': amount, 'currency': 'XOF'};

  Map<String, dynamic> orderJson({String status = 'PLACED'}) => {
    'id': 'o1',
    'reference': 'AMS-7K2Q9XHB',
    'status': status,
    'statusReason': null,
    'location': {'id': 'l1', 'name': 'Badalabougou'},
    'customer': {'name': 'Awa', 'avatarUrl': null},
    'delivery': {'landmark': 'Près du pont', 'recipientPhone': '+22370000001', 'note': ' Sans piment '},
    'lines': [
      {
        'productName': 'Riz au gras',
        'imageUrl': 'https://img/riz.jpg',
        'options': [
          {'name': 'Sauce à part'},
        ],
        'quantity': 2,
        'unitPrice': money(2500),
        'lineTotal': money(5000),
      },
    ],
    'subtotal': money(5000),
    'placedAt': '2026-12-29T11:57:00Z',
    'paidAt': '2026-12-29T11:58:00Z',
    'respondBy': '2026-12-29T12:13:00Z',
    'preparationMinutes': null,
    'expediteRequestedAt': null,
  };

  test('a page of orders is asked for and read', () async {
    server.nextResponse = {
      'items': [orderJson()],
      'page': 0,
      'size': 50,
      'total': 51,
    };

    final page = await ApiOrderRepository(
      server.client,
    ).list(statuses: {OrderStatus.placed, OrderStatus.readyForPickup}, newestFirst: false, page: 0, size: 50);

    expect(server.path, '/api/v1/vendor/orders');
    expect(server.queryParameters, {'status': 'PLACED,READY_FOR_PICKUP', 'sort': 'oldest', 'page': 0, 'size': 50});
    expect(page.hasMore, isTrue);
    final order = page.items.single;
    expect(order.shortCode, '9XHB');
    expect(order.locationName, 'Badalabougou');
    expect(order.note, 'Sans piment');
    expect(order.lines.single.options, ['Sauce à part']);
    expect(order.lines.single.lineTotal.amountMinorUnits, 5000);
    expect(order.receivedAt, DateTime.utc(2026, 12, 29, 11, 58));
    expect(order.respondBy, DateTime.utc(2026, 12, 29, 12, 13));
    expect(order.expediteRequested, isFalse);
  });

  test('one order can be read alone', () async {
    server.nextResponse = orderJson(status: 'DELIVERED');

    expect((await ApiOrderRepository(server.client).fetch('o1')).status, OrderStatus.delivered);
    expect(server.path, '/api/v1/vendor/orders/o1');
  });

  test('each answer goes to its own address', () async {
    server.nextResponse = orderJson();
    final orders = ApiOrderRepository(server.client);

    await orders.accept('o1', 20);
    await orders.reject('o1', 'Plat épuisé');
    await orders.startPreparing('o1');
    await orders.markReady('o1');
    await orders.cancel('o1', 'Panne');

    expect(server.requests.map((request) => '${request.method} ${request.path}'), [
      for (final action in ['accept', 'reject', 'prepare', 'ready', 'cancel']) 'POST /api/v1/vendor/orders/o1/$action',
    ]);
    expect(server.requests.map((request) => request.body), [
      {'preparationMinutes': 20},
      {'reason': 'Plat épuisé'},
      null,
      null,
      {'reason': 'Panne'},
    ]);
  });

  test('every paid state of the backend is known', () {
    for (final name in ['PLACED', 'ACCEPTED', 'PREPARING', 'READY_FOR_PICKUP', 'DELIVERED', 'REJECTED', 'CANCELLED']) {
      expect(OrderStatus.fromApi(name).apiName, name);
    }
    expect(() => OrderStatus.fromApi('PENDING_PAYMENT'), throwsFormatException);
  });
}
