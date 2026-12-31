import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/dispatch/data/delivery_dto.dart';
import 'package:rider_app/features/dispatch/presentation/providers/current_delivery_controller.dart';
import 'package:rider_app/features/dispatch/presentation/providers/presence_controller.dart';

import '../../../support/dispatch_json.dart';
import '../../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;
  late ProviderContainer container;

  setUp(() {
    app = RiderTestApp();
    app.repository.delivery = DeliveryDto.fromJson(deliveryJson());
    container = app.container();
    container.listen(currentDeliveryProvider, (_, _) {});
    container.listen(presenceProvider, (_, _) {});
  });

  Future<DeliveryDto?> loaded() => container.read(currentDeliveryProvider.future);

  test('loads the delivery in progress', () async {
    await loaded();

    expect(container.read(currentDeliveryProvider).value!.status, DeliveryStatus.assigned);
  });

  test('no delivery in progress is an empty value, not an error', () async {
    final fresh = RiderTestApp();

    final delivery = await fresh.container().read(currentDeliveryProvider.future);

    expect(delivery, isNull);
  });

  test('advancing moves to the next step telling the server the current one', () async {
    await loaded();

    await container.read(currentDeliveryProvider.notifier).advance();

    expect(app.repository.calls, contains('advance:delivery-1:ASSIGNED'));
    expect(container.read(currentDeliveryProvider).value!.status, DeliveryStatus.enRouteToVendor);
  });

  test('a stale step is refreshed from the server and the error is rethrown', () async {
    await loaded();
    app.repository.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'DELIVERY_STATE_CONFLICT');
    app.repository.delivery = DeliveryDto.fromJson(deliveryJson(status: 'ARRIVED_AT_VENDOR'));
    app.repository.calls.clear();

    await expectLater(
      container.read(currentDeliveryProvider.notifier).advance(),
      throwsA(isA<ApiException>().having((error) => error.code, 'code', 'DELIVERY_STATE_CONFLICT')),
    );
    await Future<void>.delayed(Duration.zero);

    expect(container.read(currentDeliveryProvider).value!.status, DeliveryStatus.arrivedAtVendor);
  });

  test('completing clears the delivery, refreshes the presence and returns the earning', () async {
    app.repository.delivery = DeliveryDto.fromJson(deliveryJson(status: 'ARRIVED_AT_CUSTOMER'));
    await loaded();

    final completed = await container.read(currentDeliveryProvider.notifier).complete('4821');

    expect(completed.driverEarning.amountMinorUnits, 1850);
    expect(app.repository.calls, contains('complete:delivery-1:4821'));
    expect(container.read(currentDeliveryProvider).value, isNull);
    expect(app.repository.calls.where((call) => call == 'presence'), isNotEmpty);
  });

  test('a wrong code keeps the delivery and lets the driver try again', () async {
    app.repository.delivery = DeliveryDto.fromJson(deliveryJson(status: 'ARRIVED_AT_CUSTOMER'));
    await loaded();
    app.repository.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'WRONG_DELIVERY_CODE');

    await expectLater(container.read(currentDeliveryProvider.notifier).complete('0000'), throwsA(isA<ApiException>()));

    expect(container.read(currentDeliveryProvider).value, isNotNull);
  });

  test('a completion whose answer was lost keeps the delivery on screen until it is sent again', () async {
    app.repository.delivery = DeliveryDto.fromJson(deliveryJson(status: 'ARRIVED_AT_CUSTOMER'));
    await loaded();
    app.repository.failNextWith = const ApiException(kind: ApiErrorKind.network);
    await expectLater(container.read(currentDeliveryProvider.notifier).complete('4821'), throwsA(isA<ApiException>()));

    app.repository.delivery = null;
    container.invalidate(currentDeliveryProvider);
    expect((await loaded())?.id, 'delivery-1');

    final completed = await container.read(currentDeliveryProvider.notifier).complete('4821');
    expect(completed.driverEarning.amountMinorUnits, 1850);
    expect(container.read(currentDeliveryProvider).value, isNull);
    container.invalidate(currentDeliveryProvider);
    expect(await loaded(), isNull);
  });

  test('a refused completion no longer keeps a delivery the server closed', () async {
    app.repository.delivery = DeliveryDto.fromJson(deliveryJson(status: 'ARRIVED_AT_CUSTOMER'));
    await loaded();
    for (final kind in [ApiErrorKind.network, ApiErrorKind.unknown]) {
      app.repository.failNextWith = ApiException(kind: kind);
      await expectLater(
        container.read(currentDeliveryProvider.notifier).complete('4821'),
        throwsA(isA<ApiException>()),
      );
    }

    app.repository.delivery = null;
    container.invalidate(currentDeliveryProvider);
    expect(await loaded(), isNull);
  });

  test('giving up clears the delivery', () async {
    await loaded();

    await container.read(currentDeliveryProvider.notifier).release('Flat tyre');

    expect(app.repository.calls, contains('release:delivery-1:Flat tyre'));
    expect(container.read(currentDeliveryProvider).value, isNull);
  });
}
