import 'package:user_app/core/money/money_dto.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/features/checkout/data/checkout_dto.dart';
import 'package:user_app/features/checkout/data/checkout_repository.dart';
import 'package:user_app/features/orders/data/order_dto.dart';
import 'package:user_app/features/orders/data/order_repository.dart';
import 'package:user_app/features/payment/data/card_payment_launcher.dart';
import 'package:user_app/features/payment/data/payment_dto.dart';
import 'package:user_app/features/payment/data/payment_repository.dart';

MoneyDto xof(int amount) => MoneyDto(amountMinorUnits: amount, currency: 'XOF');

CheckoutQuoteDto buildQuote({
  int subtotal = 7500,
  int deliveryFee = 800,
  int serviceFee = 1125,
  bool canOrder = true,
  String? cannotOrderReason,
}) =>
    CheckoutQuoteDto(
      subtotal: xof(subtotal),
      deliveryFee: xof(deliveryFee),
      serviceFee: xof(serviceFee),
      total: xof(subtotal + deliveryFee + serviceFee),
      distanceMeters: 3000,
      canOrder: canOrder,
      cannotOrderReason: cannotOrderReason,
    );

OrderLineDto buildOrderLine({String name = 'Cheeseburger', int quantity = 2, String? imageUrl}) => OrderLineDto(
      id: 'ol-$name',
      productId: 'p-1',
      productName: name,
      imageUrl: imageUrl,
      options: const [],
      quantity: quantity,
      unitPrice: xof(2500),
      lineTotal: xof(2500 * quantity),
    );

OrderDto buildOrder({
  String id = 'order-1',
  String reference = 'AMS-0001',
  OrderStatus status = OrderStatus.pendingPayment,
  DateTime? placedAt,
  DateTime? paymentDeadline,
  List<OrderLineDto>? lines,
  String? businessLogoUrl,
  String? note,
  int total = 9425,
}) {
  final placed = placedAt ?? DateTime.utc(2026, 9, 26, 12);
  return OrderDto(
    id: id,
    reference: reference,
    status: status,
    business: OrderBusinessDto(id: 'b-1', displayName: 'Chez Fatou', logoUrl: businessLogoUrl),
    location: const OrderLocationDto(id: 'loc-1', name: 'ACI 2000'),
    delivery: OrderDeliveryDto(
      latitude: 12.64,
      longitude: -8.0,
      landmark: 'blue gate near Total station',
      note: note,
      distanceMeters: 3000,
      recipientName: 'Awa',
      recipientPhone: '+22370000001',
    ),
    lines: lines ?? [buildOrderLine()],
    subtotal: xof(7500),
    deliveryFee: xof(800),
    serviceFee: xof(1125),
    total: xof(total),
    placedAt: placed,
    paymentDeadline: status == OrderStatus.pendingPayment
        ? (paymentDeadline ?? placed.add(const Duration(minutes: 15)))
        : null,
  );
}

class FakeCheckoutRepository implements CheckoutRepository {
  CheckoutQuoteDto quoteResult = buildQuote();
  OrderDto orderResult = buildOrder();
  ApiException? quoteError;
  ApiException? placeError;
  final List<CheckoutRequestDto> quoteRequests = [];
  final List<CheckoutRequestDto> placedRequests = [];
  final List<MoneyDto> expectedTotals = [];

  @override
  Future<CheckoutQuoteDto> quote(CheckoutRequestDto request) async {
    quoteRequests.add(request);
    if (quoteError != null) throw quoteError!;
    return quoteResult;
  }

  @override
  Future<OrderDto> placeOrder(CheckoutRequestDto request, MoneyDto expectedTotal) async {
    placedRequests.add(request);
    expectedTotals.add(expectedTotal);
    if (placeError != null) {
      final error = placeError!;
      placeError = null;
      throw error;
    }
    return orderResult;
  }
}

class FakeOrderRepository implements OrderRepository {
  List<OrderDto> orders = [];
  ApiException? listError;
  ApiException? cancelError;
  final List<String> cancelled = [];
  int listCalls = 0;
  int pageSize = 20;

  @override
  Future<OrderPage> list({int page = 0, int size = 20}) async {
    listCalls++;
    if (listError != null) throw listError!;
    final start = page * size;
    final items = orders.skip(start).take(size).toList();
    return OrderPage(items: items, page: page, size: size, total: orders.length);
  }

  @override
  Future<OrderDto> get(String orderId) async => orders.firstWhere((order) => order.id == orderId);

  @override
  Future<OrderDto> cancel(String orderId) async {
    if (cancelError != null) throw cancelError!;
    cancelled.add(orderId);
    final index = orders.indexWhere((order) => order.id == orderId);
    final current = orders[index];
    orders[index] = buildOrder(id: current.id, reference: current.reference, status: OrderStatus.cancelled);
    return orders[index];
  }
}

class FakePaymentRepository implements PaymentRepository {
  String? publishableKey = 'pk_test_123';
  List<PaymentStatus> statuses = [PaymentStatus.captured];
  ApiException? startError;
  final List<String> started = [];
  int statusCalls = 0;
  int confirmCalls = 0;

  @override
  Future<StartedPaymentDto> start(String orderId) async {
    started.add(orderId);
    if (startError != null) throw startError!;
    return StartedPaymentDto(
      paymentId: 'pay-1',
      status: PaymentStatus.pending,
      amount: xof(9425),
      clientSecret: 'secret_123',
      publishableKey: publishableKey,
    );
  }

  @override
  Future<PaymentStatusDto> confirm(String orderId) async {
    confirmCalls++;
    return _nextStatus();
  }

  @override
  Future<PaymentStatusDto> status(String orderId) async => _nextStatus();

  PaymentStatusDto _nextStatus() {
    final index = statusCalls < statuses.length ? statusCalls : statuses.length - 1;
    statusCalls++;
    return PaymentStatusDto(paymentId: 'pay-1', status: statuses[index], amount: xof(9425));
  }
}

class FakeCardPaymentLauncher implements CardPaymentLauncher {
  CardPaymentOutcome outcome = CardPaymentOutcome.succeeded;
  String? failureMessage;
  final List<({String publishableKey, String clientSecret})> calls = [];

  @override
  Future<CardPaymentResult> pay({
    required String publishableKey,
    required String clientSecret,
    required String merchantName,
  }) async {
    calls.add((publishableKey: publishableKey, clientSecret: clientSecret));
    return CardPaymentResult(outcome, failureMessage: failureMessage);
  }
}
