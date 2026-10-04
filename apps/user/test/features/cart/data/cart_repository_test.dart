import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/features/cart/data/cart_repository.dart';

import '../../../support/recording_http_adapter.dart';

Map<String, dynamic> _cartJson() => {
      'location': {'id': 'loc-1', 'name': 'ACI 2000', 'businessDisplayName': 'Chez Fatou'},
      'lines': [
        {
          'id': 'line-1',
          'productId': 'p-1',
          'productName': 'Cheeseburger',
          'options': [
            {'id': 'o-2', 'name': 'Large'},
          ],
          'quantity': 2,
          'unitPrice': {'amountMinorUnits': 3000, 'currency': 'XOF'},
          'currentUnitPrice': {'amountMinorUnits': 3200, 'currency': 'XOF'},
          'priceChanged': true,
          'lineTotal': {'amountMinorUnits': 6400, 'currency': 'XOF'},
          'available': true,
        },
      ],
      'subtotal': {'amountMinorUnits': 6400, 'currency': 'XOF'},
      'canOrder': true,
      'cannotOrderReason': null,
    };

void main() {
  late RecordingHttpAdapter adapter;
  late CartRepository repository;

  setUp(() {
    adapter = RecordingHttpAdapter();
    repository = CartRepository(adapter.client);
  });

  test('reads the current cart and maps its lines', () async {
    adapter.nextResponse = _cartJson();

    final cart = await repository.fetch();

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/customer/cart');
    expect(cart.location?.businessDisplayName, 'Chez Fatou');
    expect(cart.lineCount, 1);
    expect(cart.itemCount, 2);
    expect(cart.subtotal.amountMinorUnits, 6400);
    final line = cart.lines.single;
    expect(line.productName, 'Cheeseburger');
    expect(line.options.single.name, 'Large');
    expect(line.priceChanged, isTrue);
    expect(line.lineTotal?.amountMinorUnits, 6400);
  });

  test('an empty cart has no location and no lines', () async {
    adapter.nextResponse = {
      'location': null,
      'lines': [],
      'subtotal': {'amountMinorUnits': 0, 'currency': 'XOF'},
      'canOrder': false,
      'cannotOrderReason': null,
    };

    final cart = await repository.fetch();

    expect(cart.isEmpty, isTrue);
    expect(cart.location, isNull);
    expect(cart.itemCount, 0);
  });

  test('adds an item posting the location, product, options and quantity', () async {
    adapter.nextResponse = _cartJson();
    adapter.statusCode = 201;

    final cart = await repository.addItem(
      locationId: 'loc-1',
      productId: 'p-1',
      optionIds: const ['o-2'],
      quantity: 2,
    );

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/cart/items');
    expect(adapter.body, {
      'locationId': 'loc-1',
      'productId': 'p-1',
      'optionIds': ['o-2'],
      'quantity': 2,
    });
    expect(cart.itemCount, 2);
  });

  test('adding from another restaurant surfaces the conflict code', () async {
    adapter.statusCode = 409;
    adapter.nextResponse = {'status': 409, 'detail': 'Cart belongs to another location', 'code': 'CONFLICT'};

    expect(
      () => repository.addItem(locationId: 'loc-2', productId: 'p-9', optionIds: const [], quantity: 1),
      throwsA(
        isA<ApiException>().having((error) => error.code, 'code', 'CONFLICT'),
      ),
    );
  });

  test('clears the cart', () async {
    adapter.statusCode = 204;
    adapter.nextResponse = null;

    await repository.clear();

    expect(adapter.method, 'DELETE');
    expect(adapter.path, '/api/v1/customer/cart');
  });

  test('changes the quantity of a line with a PUT to that line', () async {
    adapter.nextResponse = _cartJson();

    final cart = await repository.changeQuantity('line-1', 3);

    expect(adapter.method, 'PUT');
    expect(adapter.path, '/api/v1/customer/cart/items/line-1');
    expect(adapter.body, {'quantity': 3});
    expect(cart.lineCount, 1);
  });

  test('removes a line with a DELETE on that line and returns the cart', () async {
    adapter.nextResponse = _cartJson();

    final cart = await repository.removeLine('line-1');

    expect(adapter.method, 'DELETE');
    expect(adapter.path, '/api/v1/customer/cart/items/line-1');
    expect(cart.subtotal.amountMinorUnits, 6400);
  });
}
