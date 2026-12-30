import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/core/providers/network_providers.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/orders/presentation/providers/order_history_provider.dart';

import '../support/fake_order_repository.dart';
import '../support/test_orders.dart';

void main() {
  late FakeOrderRepository orders;
  late ProviderContainer container;

  setUp(() {
    orders = FakeOrderRepository()
      ..orders = [
        for (var i = 10; i < 45; i++)
          testOrder(
            'D0$i',
            status: OrderStatus.delivered,
            paidAgo: Duration(minutes: i),
          ),
      ];
    container = ProviderContainer(overrides: [orderRepositoryProvider.overrideWithValue(orders)]);
    addTearDown(container.dispose);
    container.listen(orderHistoryProvider, (_, _) {});
  });

  test('a change made while more is loading is kept, and the rest still arrives', () async {
    await container.read(orderHistoryProvider.future);
    final list = container.read(orderHistoryProvider.notifier);
    orders.listGate = Completer();
    final loading = list.loadMore();
    await list.change(
      () async {},
      (current) => current.mapped((order) => order.id == 'id-D010' ? testOrder('NEW1') : order),
    );
    orders.listGate!.complete();
    await loading;

    final loaded = container.read(orderHistoryProvider).requireValue;
    expect(loaded.items.first.id, 'id-NEW1');
    expect(loaded.items, hasLength(35));
    expect((loaded.loadingMore, loaded.hasMore), (false, false));
  });

  test('a refresh that finishes first wins over the older page', () async {
    await container.read(orderHistoryProvider.future);
    final list = container.read(orderHistoryProvider.notifier);
    final gate = orders.listGate = Completer();
    final loading = list.loadMore();
    orders.listGate = null;
    await list.refresh();
    gate.complete();
    await loading;

    final loaded = container.read(orderHistoryProvider).requireValue;
    expect(loaded.items, hasLength(20));
    expect((loaded.page, loaded.loadingMore), (0, false));
  });
}
