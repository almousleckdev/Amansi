import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_order_progress/amansi_order_progress.dart';
import 'package:amansi_order_progress/testing.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/order_progress/order_progress_registration.dart';

import '../../support/fake_order_progress_api.dart';

void main() {
  const phone = OrderProgressToken(value: 'aa');
  const order = OrderProgressToken(value: 'bb', target: (subject: ProgressSubject.order, id: 'order-1'));
  late FakeOrderProgressApi api;
  late FakeOrderProgressDisplay display;
  late OrderProgressRegistration registration;

  setUp(() {
    api = FakeOrderProgressApi();
    display = FakeOrderProgressDisplay();
    registration = OrderProgressRegistration(api: api, display: display, environment: () async => 'SANDBOX');
  });

  test('the phone and each order are registered', () async {
    await registration.start();
    display.tokenEvents
      ..add(phone)
      ..add(order);
    await pumpEventQueue();

    expect(display.starts, 1);
    expect(api.registered, [('aa', null, 'SANDBOX'), ('bb', 'order-1', 'SANDBOX')]);
  });

  test('a token the network lost is sent again until it arrives', () {
    fakeAsync((async) {
      api.failure = ApiErrorKind.network;
      registration.start();
      display.tokenEvents
        ..add(phone)
        ..add(order);
      async.flushMicrotasks();
      api.registered.clear();
      api.failure = null;

      async.elapse(const Duration(seconds: 5));
      expect(api.registered.map((sent) => sent.$1), ['aa', 'bb']);

      async.elapse(const Duration(minutes: 5));
      expect(api.registered, hasLength(2));
    });
  });

  test('a refused token is not sent again', () {
    fakeAsync((async) {
      api.failure = ApiErrorKind.accountNotFound;
      registration.start();
      display.tokenEvents.add(order);
      async.elapse(const Duration(minutes: 5));

      expect(api.registered, hasLength(1));
    });
  });

  test('stopping clears the lock screen and forgets what was waiting', () {
    fakeAsync((async) {
      api.failure = ApiErrorKind.network;
      registration.start();
      display.tokenEvents.add(phone);
      async.flushMicrotasks();

      registration.stop();
      async.elapse(const Duration(minutes: 5));
      display.tokenEvents.add(order);
      async.flushMicrotasks();

      expect(display.clears, 1);
      expect(api.registered, hasLength(1));
    });
  });
}
