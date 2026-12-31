import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/checkout/data/checkout_request_dto.dart';
import 'package:user_app/features/checkout/data/checkout_repository.dart';

import '../../addresses/support/fakes.dart';
import '../../orders/data/order_repository_test.dart' show orderJson;

Map<String, dynamic> _price(int amount) => {'amountMinorUnits': amount, 'currency': 'XOF'};

void main() {
  late RecordingHttpAdapter adapter;
  late CheckoutRepository repository;
  final address = buildAddress(id: 'addr-1', recipientName: 'Awa', recipientPhone: '+22370000001');

  setUp(() {
    adapter = RecordingHttpAdapter();
    repository = CheckoutRepository(adapter.client);
  });

  test('asks for the quote of the saved address with its recipient', () async {
    adapter.nextResponse = {
      'subtotal': _price(6000),
      'deliveryFee': _price(800),
      'commission': _price(900),
      'total': _price(7700),
      'distanceMeters': 3000,
      'canOrder': true,
      'cannotOrderReason': null,
    };

    final quote = await repository.quote(CheckoutRequestDto(address: address));

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/checkout/quote');
    expect(adapter.body, {'addressId': 'addr-1', 'recipientName': 'Awa', 'recipientPhone': '+22370000001'});
    expect(quote.deliveryFee.amountMinorUnits, 800);
    expect(quote.serviceFee.amountMinorUnits, 900);
    expect(quote.total.amountMinorUnits, 7700);
    expect(quote.canOrder, isTrue);
  });

  test('reports why a quote cannot be ordered', () async {
    adapter.nextResponse = {
      'subtotal': _price(6000),
      'deliveryFee': _price(0),
      'commission': _price(0),
      'total': _price(6000),
      'distanceMeters': 0,
      'canOrder': false,
      'cannotOrderReason': 'OUTSIDE_DELIVERY_AREA',
    };

    final quote = await repository.quote(CheckoutRequestDto(address: address));

    expect(quote.canOrder, isFalse);
    expect(quote.cannotOrderReason, 'OUTSIDE_DELIVERY_AREA');
  });

  test('places the order with the trimmed note and the total the customer saw', () async {
    adapter
      ..statusCode = 201
      ..nextResponse = orderJson();

    final order = await repository.placeOrder(
      CheckoutRequestDto(address: address, note: '  No spice  '),
      const MoneyDto(amountMinorUnits: 7700, currency: 'XOF'),
      requestId: 'request-1',
    );

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/orders');
    expect(adapter.body, {
      'addressId': 'addr-1',
      'recipientName': 'Awa',
      'recipientPhone': '+22370000001',
      'deliveryNote': 'No spice',
      'expectedTotal': {'amountMinorUnits': 7700, 'currency': 'XOF'},
      'requestId': 'request-1',
    });
    expect(order.reference, 'AMS-0001');
  });

  test('leaves the note out when it is empty', () async {
    adapter.nextResponse = orderJson();

    await repository.placeOrder(
      CheckoutRequestDto(address: address, note: '   '),
      const MoneyDto(amountMinorUnits: 7700, currency: 'XOF'),
      requestId: 'request-1',
    );

    expect((adapter.body as Map).containsKey('deliveryNote'), isFalse);
  });

  test('exposes the code of a changed total so the app can ask for a new quote', () async {
    adapter
      ..statusCode = 409
      ..nextResponse = {'detail': 'the total has changed', 'code': 'TOTAL_CHANGED'};

    await expectLater(
      repository.placeOrder(
        CheckoutRequestDto(address: address),
        const MoneyDto(amountMinorUnits: 1, currency: 'XOF'),
        requestId: 'request-1',
      ),
      throwsA(isA<ApiException>().having((error) => error.code, 'code', 'TOTAL_CHANGED')),
    );
  });

  test('sends the promo code with the quote and reads the discount lines and the refused codes', () async {
    adapter.nextResponse = {
      'subtotal': _price(6000),
      'deliveryFee': _price(800),
      'commission': _price(900),
      'discount': _price(500),
      'discounts': [
        {'label': 'SAVE500', 'target': 'FOOD', 'amount': _price(500)},
      ],
      'rejectedCodes': [
        {'code': 'OLDCODE1', 'reason': 'EXPIRED'},
      ],
      'total': _price(7200),
      'distanceMeters': 3000,
      'canOrder': true,
      'cannotOrderReason': null,
    };

    final quote = await repository.quote(CheckoutRequestDto(address: address, couponCodes: const ['SAVE500']));

    expect(adapter.body, containsPair('couponCodes', ['SAVE500']));
    expect(quote.discount.amountMinorUnits, 500);
    expect(quote.discounts.single.label, 'SAVE500');
    expect(quote.discounts.single.amount.amountMinorUnits, 500);
    expect(quote.rejectedCodes.single.reason, 'EXPIRED');
    expect(quote.total.amountMinorUnits, 7200);
  });

  test('sends no code field when no code was entered', () {
    expect(CheckoutRequestDto(address: address).toJson().containsKey('couponCodes'), isFalse);
  });
}
