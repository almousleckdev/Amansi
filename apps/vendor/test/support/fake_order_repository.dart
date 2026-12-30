import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/orders/data/order_page.dart';
import 'package:vendor_app/features/orders/data/order_repository.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/orders/data/vendor_order.dart';

import 'test_orders.dart';

class FakeOrderRepository implements OrderRepository {
  List<VendorOrder> orders = [];
  ApiException? listFailure;
  ApiException? actionFailure;
  ApiException? fetchFailure;
  Completer<void>? listGate;
  int lists = 0;
  final List<String> actions = [];

  @override
  Future<OrderPage> list({
    required Set<OrderStatus> statuses,
    required bool newestFirst,
    required int page,
    required int size,
  }) async {
    lists++;
    final found = orders.where((order) => statuses.contains(order.status)).toList()
      ..sort((a, b) => newestFirst ? b.receivedAt.compareTo(a.receivedAt) : a.receivedAt.compareTo(b.receivedAt));
    if (listGate case final gate?) await gate.future;
    if (listFailure case final failure?) throw failure;
    return OrderPage(items: found.skip(page * size).take(size).toList(), page: page, size: size, total: found.length);
  }

  @override
  Future<VendorOrder> fetch(String orderId) async {
    if (fetchFailure case final failure?) throw failure;
    return orders.firstWhere((order) => order.id == orderId);
  }

  VendorOrder _answer(String action, String orderId, OrderStatus next, {String? reason, int? minutes}) {
    if (actionFailure case final failure?) throw failure;
    final code = orderId.substring(3);
    actions.add([action, code, ?reason, ?minutes].join(' '));
    final answered = testOrder(code, status: next, statusReason: reason, preparationMinutes: minutes ?? 20);
    orders = [for (final order in orders) order.id == orderId ? answered : order];
    return answered;
  }

  @override
  Future<VendorOrder> accept(String orderId, int preparationMinutes) async =>
      _answer('accept', orderId, OrderStatus.accepted, minutes: preparationMinutes);

  @override
  Future<VendorOrder> reject(String orderId, String reason) async =>
      _answer('reject', orderId, OrderStatus.rejected, reason: reason);

  @override
  Future<VendorOrder> startPreparing(String orderId) async => _answer('prepare', orderId, OrderStatus.preparing);

  @override
  Future<VendorOrder> markReady(String orderId) async => _answer('ready', orderId, OrderStatus.readyForPickup);

  @override
  Future<VendorOrder> cancel(String orderId, String reason) async =>
      _answer('cancel', orderId, OrderStatus.cancelled, reason: reason);
}
