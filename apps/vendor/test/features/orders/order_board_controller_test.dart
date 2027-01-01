import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/core/providers/network_providers.dart';
import 'package:vendor_app/features/orders/data/board_order.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/orders/data/vendor_order.dart';
import 'package:vendor_app/features/orders/presentation/providers/order_board.dart';
import 'package:vendor_app/features/orders/presentation/providers/order_board_controller.dart';
import 'package:vendor_app/features/orders/presentation/providers/order_board_provider.dart';

import '../../support/fake_order_repository.dart';
import '../../support/fake_table_service_repository.dart';
import '../../support/test_orders.dart';

void main() {
  late FakeOrderRepository orders;
  late ProviderContainer container;

  setUp(() {
    orders = FakeOrderRepository();
    container = ProviderContainer(
      overrides: [
        orderRepositoryProvider.overrideWithValue(orders),
        tableServiceRepositoryProvider.overrideWithValue(FakeTableServiceRepository()),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<OrderBoard> start() {
    container.listen(orderBoardProvider, (_, _) {});
    return container.read(orderBoardProvider.future);
  }

  OrderBoardController controller() => container.read(orderBoardProvider.notifier);
  OrderBoard board() => container.read(orderBoardProvider).requireValue;
  List<String> codes(List<BoardOrder> list) => [for (final order in list.cast<VendorOrder>()) order.shortCode];

  test('open orders are sorted by what to do next', () async {
    orders.orders = [
      testOrder('NEW1', paidAgo: const Duration(minutes: 1)),
      testOrder('NEW9', paidAgo: const Duration(minutes: 9)),
      testOrder('SOON', status: OrderStatus.preparing, acceptedAgo: const Duration(minutes: 15)),
      testOrder('LATE', status: OrderStatus.accepted, acceptedAgo: const Duration(minutes: 30)),
      testOrder('BAGS', status: OrderStatus.readyForPickup),
      testOrder('DONE', status: OrderStatus.delivered),
    ];
    await start();

    expect(codes(board().waiting), ['NEW9', 'NEW1']);
    expect(codes(board().kitchen), ['LATE', 'SOON']);
    expect(codes(board().ready), ['BAGS']);
  });

  test('a busy restaurant sees every order, not only the first page', () async {
    orders.orders = [for (var i = 0; i < 120; i++) testOrder('N$i', paidAgo: Duration(seconds: i))];

    expect((await start()).waiting, hasLength(120));
  });

  test('a lost connection keeps the orders and says they may be old', () async {
    orders.orders = [testOrder('9XHB')];
    await start();
    orders.listFailure = const ApiException(kind: ApiErrorKind.network);
    await controller().refresh();
    expect(codes(board().waiting), ['9XHB']);
    expect(board().upToDate, isFalse);

    orders.listFailure = null;
    await controller().refresh();
    expect(board().upToDate, isTrue);
  });

  test('a failed start recovers by itself', () async {
    orders.listFailure = const ApiException(kind: ApiErrorKind.network);
    await expectLater(start(), throwsA(isA<ApiException>()));
    orders
      ..listFailure = null
      ..orders = [testOrder('9XHB')];
    await controller().refresh();

    expect(codes(board().waiting), ['9XHB']);
  });

  test('an answer moves the order at once, and an older list never brings it back', () async {
    orders.orders = [testOrder('9XHB')];
    await start();
    final gate = orders.listGate = Completer<void>();
    final slowRefresh = controller().refresh();

    await controller().apply((repository) => repository.accept('id-9XHB', 20));
    expect(codes(board().kitchen), ['9XHB']);

    gate.complete();
    await slowRefresh;
    expect(board().waiting, isEmpty);
    expect(codes(board().kitchen), ['9XHB']);
  });

  test('a refused order leaves the board', () async {
    orders.orders = [testOrder('9XHB')];
    await start();
    await controller().apply((repository) => repository.reject('id-9XHB', 'Panne'));

    expect(board().orders, isEmpty);
  });

  test('an order answered elsewhere is refreshed, and the failure is still told', () async {
    orders.orders = [testOrder('9XHB')];
    await start();
    orders
      ..actionFailure = const ApiException(kind: ApiErrorKind.conflict)
      ..orders = [testOrder('9XHB', status: OrderStatus.accepted)];

    await expectLater(
      controller().apply((repository) => repository.accept('id-9XHB', 20)),
      throwsA(isA<ApiException>()),
    );
    expect(codes(board().kitchen), ['9XHB']);
  });
}
