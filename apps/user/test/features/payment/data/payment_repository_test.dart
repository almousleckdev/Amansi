import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/payment/data/payment_status.dart';
import 'package:user_app/features/payment/data/payment_repository.dart';

import '../../../support/recording_http_adapter.dart';

Map<String, dynamic> _price(int amount) => {'amountMinorUnits': amount, 'currency': 'XOF'};

void main() {
  late RecordingHttpAdapter adapter;
  late PaymentRepository repository;

  setUp(() {
    adapter = RecordingHttpAdapter();
    repository = PaymentRepository(adapter.client);
  });

  test('starts the payment and receives the client secret with the publishable key', () async {
    adapter.nextResponse = {
      'paymentId': 'pay-1',
      'status': 'PENDING',
      'amount': _price(7700),
      'clientSecret': 'secret_123',
      'publishableKey': 'pk_test_123',
    };

    final started = await repository.start('order-1');

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/orders/order-1/payment');
    expect(started.clientSecret, 'secret_123');
    expect(started.publishableKey, 'pk_test_123');
    expect(started.amount.amountMinorUnits, 7700);
    expect(started.status, PaymentStatus.pending);
  });

  test('has no publishable key when the server does not send one', () async {
    adapter.nextResponse = {
      'paymentId': 'pay-1',
      'status': 'PENDING',
      'amount': _price(7700),
      'clientSecret': 'secret_123',
      'publishableKey': null,
    };

    expect((await repository.start('order-1')).publishableKey, isNull);
  });

  test('reads the payment status', () async {
    adapter.nextResponse = {'paymentId': 'pay-1', 'status': 'CAPTURED', 'amount': _price(7700)};

    final status = await repository.status('order-1');

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/customer/orders/order-1/payment');
    expect(status.status, PaymentStatus.captured);
  });

  test('asks the server to confirm the payment with the provider', () async {
    adapter.nextResponse = {'paymentId': 'pay-1', 'status': 'CAPTURED', 'amount': _price(7700)};

    final status = await repository.confirm('order-1');

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/orders/order-1/payment/confirm');
    expect(status.status, PaymentStatus.captured);
  });
}
