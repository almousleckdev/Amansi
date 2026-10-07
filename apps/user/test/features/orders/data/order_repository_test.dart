import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/data/order_repository.dart';

import '../../../support/recording_http_adapter.dart';

Map<String, dynamic> _price(int amount) => {'amountMinorUnits': amount, 'currency': 'XOF'};

Map<String, dynamic> orderJson({
  String status = 'PENDING_PAYMENT',
  String? paymentDeadline = '2026-09-26T12:15:00Z',
  Map<String, dynamic>? estimatedArrival,
}) =>
    {
      'id': 'order-1',
      'reference': 'AMS-0001',
      'status': status,
      'business': {'id': 'b-1', 'displayName': 'Chez Fatou', 'logoUrl': 'https://img.test/logo.png'},
      'location': {'id': 'loc-1', 'name': 'ACI 2000'},
      'delivery': {
        'latitude': 12.64,
        'longitude': -8.0,
        'landmark': 'blue gate',
        'label': 'Home',
        'note': 'No spice',
        'distanceMeters': 3000,
        'recipientName': 'Awa',
        'recipientPhone': '+22370000001',
        'street': 'Rue 12',
        'neighborhood': 'ACI',
        'city': 'Bamako',
        'buildingDetails': 'Floor 2',
      },
      'lines': [
        {
          'id': 'l-1',
          'productId': 'p-1',
          'productName': 'Cheeseburger',
          'imageUrl': 'https://img.test/burger.png',
          'options': [
            {'id': 'o-1', 'name': 'Large', 'priceDelta': _price(500)},
          ],
          'quantity': 2,
          'unitPrice': _price(3000),
          'lineTotal': _price(6000),
        },
      ],
      'subtotal': _price(6000),
      'deliveryFee': _price(800),
      'commission': _price(900),
      'total': _price(7700),
      'placedAt': '2026-09-26T12:00:00Z',
      'paidAt': null,
      'acceptedAt': null,
      'preparingAt': null,
      'readyAt': null,
      'rejectedAt': null,
      'cancelledAt': null,
      'statusReason': null,
      'paymentDeadline': paymentDeadline,
      'preparationMinutes': null,
      'estimatedArrival': estimatedArrival,
    };

void main() {
  late RecordingHttpAdapter adapter;
  late OrderRepository repository;

  setUp(() {
    adapter = RecordingHttpAdapter();
    repository = OrderRepository(adapter.client);
  });

  test('reads an order with its dishes, pictures, fees, address and payment deadline', () async {
    adapter.nextResponse = orderJson();

    final order = await repository.get('order-1');

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/customer/orders/order-1');
    expect(order.status, OrderStatus.pendingPayment);
    expect(order.business.logoUrl, 'https://img.test/logo.png');
    expect(order.lines.single.imageUrl, 'https://img.test/burger.png');
    expect(order.lines.single.options, ['Large']);
    expect(order.itemCount, 2);
    expect(order.subtotal.amountMinorUnits, 6000);
    expect(order.deliveryFee.amountMinorUnits, 800);
    expect(order.serviceFee.amountMinorUnits, 900);
    expect(order.total.amountMinorUnits, 7700);
    expect(order.paymentDeadline, DateTime.utc(2026, 9, 26, 12, 15));
    expect(order.awaitsPayment, isTrue);
    expect(order.delivery.fullAddress, 'blue gate, Floor 2, Rue 12, ACI, Bamako');
    expect(order.delivery.note, 'No spice');
  });

  test('reads the estimated arrival built from the restaurant preparation time', () async {
    adapter.nextResponse = orderJson(
      status: 'ACCEPTED',
      paymentDeadline: null,
      estimatedArrival: {'earliest': '2026-09-26T12:40:00Z', 'latest': '2026-09-26T12:55:00Z'},
    );

    final order = await repository.get('order-1');

    expect(order.estimatedArrival?.earliest, DateTime.utc(2026, 9, 26, 12, 40));
    expect(order.estimatedArrival?.latest, DateTime.utc(2026, 9, 26, 12, 55));
  });

  test('an order without an estimate has none', () async {
    adapter.nextResponse = orderJson(status: 'PLACED', paymentDeadline: null);

    expect((await repository.get('order-1')).estimatedArrival, isNull);
  });

  test('a paid order has no payment deadline and does not await payment', () async {
    adapter.nextResponse = orderJson(status: 'PLACED', paymentDeadline: null);

    final order = await repository.get('order-1');

    expect(order.paymentDeadline, isNull);
    expect(order.awaitsPayment, isFalse);
  });

  test('lists a page of orders', () async {
    adapter.nextResponse = {
      'items': [orderJson()],
      'page': 0,
      'size': 20,
      'total': 25,
    };

    final page = await repository.list();

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/customer/orders');
    expect(adapter.queryParameters, {'page': 0, 'size': 20});
    expect(page.items.single.reference, 'AMS-0001');
    expect(page.total, 25);
    expect(page.hasMore, isTrue);
  });

  test('knows when it is the last page', () async {
    adapter.nextResponse = {
      'items': [orderJson()],
      'page': 1,
      'size': 20,
      'total': 21,
    };

    expect((await repository.list(page: 1)).hasMore, isFalse);
  });

  test('cancels an order', () async {
    adapter.nextResponse = orderJson(status: 'CANCELLED', paymentDeadline: null);

    final order = await repository.cancel('order-1', 'Changed my mind');

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/orders/order-1/cancel');
    expect(order.status, OrderStatus.cancelled);
  });

  test('turns a server rule violation into an api exception', () async {
    adapter
      ..statusCode = 409
      ..nextResponse = {'detail': 'cannot cancel', 'code': 'CONFLICT'};

    await expectLater(
      repository.cancel('order-1', 'Changed my mind'),
      throwsA(isA<ApiException>().having((error) => error.kind, 'kind', ApiErrorKind.domainRuleViolated)),
    );
  });

  test('knows which statuses are in progress, closed, or can be cancelled by the customer', () {
    expect(OrderStatus.pendingPayment.canBeCancelledByCustomer, isTrue);
    expect(OrderStatus.placed.canBeCancelledByCustomer, isTrue);
    expect(OrderStatus.accepted.canBeCancelledByCustomer, isFalse);
    expect(OrderStatus.cancelled.isClosed, isTrue);
    expect(OrderStatus.rejected.isClosed, isTrue);
    expect(OrderStatus.preparing.isInProgress, isTrue);
    expect(OrderStatus.delivered.isInProgress, isFalse);
    expect(OrderStatus.delivered.isClosed, isFalse);
    expect(OrderStatus.delivered.canBeCancelledByCustomer, isFalse);
    expect(OrderStatus.parse('DELIVERED'), OrderStatus.delivered);
  });
}
