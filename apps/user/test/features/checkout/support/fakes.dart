import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:user_app/core/money/discount_line_dto.dart';
import 'package:user_app/features/checkout/data/rejected_code_dto.dart';
import 'package:user_app/features/checkout/data/checkout_quote_dto.dart';
import 'package:user_app/features/checkout/data/checkout_request_dto.dart';
import 'package:user_app/features/checkout/data/checkout_repository.dart';
import 'package:user_app/features/orders/data/delivery_details_change.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/data/order_dto.dart';
import 'package:user_app/features/orders/data/order_business_dto.dart';
import 'package:user_app/features/orders/data/order_location_dto.dart';
import 'package:user_app/features/orders/data/order_delivery_dto.dart';
import 'package:user_app/features/orders/data/order_line_dto.dart';
import 'package:user_app/features/orders/data/order_page.dart';
import 'package:user_app/features/orders/data/order_repository.dart';
import 'package:user_app/features/payment/data/card_payment_outcome.dart';
import 'package:user_app/features/payment/data/card_payment_result.dart';
import 'package:user_app/features/payment/data/card_payment_launcher.dart';
import 'package:user_app/features/payment/data/payment_status.dart';
import 'package:user_app/features/payment/data/started_payment_dto.dart';
import 'package:user_app/features/payment/data/payment_status_dto.dart';
import 'package:user_app/features/payment/data/payment_repository.dart';

MoneyDto xof(int amount) => MoneyDto(amountMinorUnits: amount, currency: 'XOF');

CheckoutQuoteDto buildQuote({
  int subtotal = 7500,
  int deliveryFee = 800,
  int serviceFee = 1125,
  bool canOrder = true,
  String? cannotOrderReason,
  int minimumOrder = 5000,
  MoneyDto? discount,
  List<DiscountLineDto> discounts = const [],
  List<RejectedCodeDto> rejectedCodes = const [],
}) => CheckoutQuoteDto(
  subtotal: xof(subtotal),
  deliveryFee: xof(deliveryFee),
  serviceFee: xof(serviceFee),
  discount: discount ?? xof(0),
  discounts: discounts,
  rejectedCodes: rejectedCodes,
  total: xof(subtotal + deliveryFee + serviceFee - (discount?.amountMinorUnits ?? 0)),
  distanceMeters: 3000,
  canOrder: canOrder,
  cannotOrderReason: cannotOrderReason,
  minimumOrder: xof(minimumOrder),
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
  final List<String> requestIds = [];
  final List<MoneyDto> expectedTotals = [];

  @override
  Future<CheckoutQuoteDto> quote(CheckoutRequestDto request) async {
    quoteRequests.add(request);
    if (quoteError != null) throw quoteError!;
    return quoteResult;
  }

  @override
  Future<OrderDto> placeOrder(CheckoutRequestDto request, MoneyDto expectedTotal, {required String requestId}) async {
    placedRequests.add(request);
    requestIds.add(requestId);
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
  ApiException? getError;
  ApiException? cancelError;
  final List<String> cancelled = [];
  final List<String> cancelReasons = [];
  final List<String> expedited = [];
  final List<String> removed = [];
  final List<bool> includedRemoved = [];
  ApiException? removeError;
  final List<DeliveryDetailsChange> detailChanges = [];
  ApiException? requestError;
  int listCalls = 0;
  Duration listLatency = Duration.zero;
  int pageSize = 20;
  final List<int> requestedSizes = [];

  @override
  Future<OrderPage> list({int page = 0, int size = 20, bool includeRemoved = false}) async {
    listCalls++;
    requestedSizes.add(size);
    includedRemoved.add(includeRemoved);
    if (listLatency > Duration.zero) await Future<void>.delayed(listLatency);
    if (listError != null) throw listError!;
    final start = page * size;
    final items = orders.skip(start).take(size).toList();
    return OrderPage(items: items, page: page, size: size, total: orders.length);
  }

  @override
  Future<void> removeFromHistory(String orderId) async {
    if (removeError != null) throw removeError!;
    removed.add(orderId);
    orders.removeWhere((order) => order.id == orderId);
  }

  @override
  Future<OrderDto> get(String orderId) async {
    if (getError != null) throw getError!;
    return orders.firstWhere((order) => order.id == orderId);
  }

  @override
  Future<OrderDto> requestExpedite(String orderId) async {
    if (requestError != null) throw requestError!;
    expedited.add(orderId);
    return orders.firstWhere((order) => order.id == orderId);
  }

  @override
  Future<OrderDto> changeDeliveryDetails(String orderId, DeliveryDetailsChange change) async {
    if (requestError != null) throw requestError!;
    detailChanges.add(change);
    return orders.firstWhere((order) => order.id == orderId);
  }

  @override
  Future<OrderDto> cancel(String orderId, String reason) async {
    if (cancelError != null) throw cancelError!;
    cancelled.add(orderId);
    cancelReasons.add(reason);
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
