import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import '../../../core/json/json_time_reader.dart';
import '../../../core/money/discount_line_dto.dart';
import 'arrival_window_dto.dart';
import 'order_status.dart';
import 'order_business_dto.dart';
import 'order_location_dto.dart';
import 'order_delivery_dto.dart';
import 'order_line_dto.dart';

class OrderDto {
  const OrderDto({
    required this.id,
    required this.reference,
    required this.status,
    required this.business,
    required this.location,
    required this.delivery,
    required this.lines,
    required this.subtotal,
    required this.deliveryFee,
    required this.serviceFee,
    required this.total,
    required this.placedAt,
    this.paidAt,
    this.acceptedAt,
    this.preparingAt,
    this.readyAt,
    this.deliveredAt,
    this.rejectedAt,
    this.cancelledAt,
    this.statusReason,
    this.paymentDeadline,
    this.estimatedArrival,
    this.expediteRequestedAt,
    this.discounts = const [],
  });

  factory OrderDto.fromJson(Map<String, dynamic> json) => OrderDto(
    id: json['id'] as String,
    reference: json['reference'] as String,
    status: OrderStatus.parse(json['status'] as String),
    business: OrderBusinessDto.fromJson(json['business'] as Map<String, dynamic>),
    location: OrderLocationDto.fromJson(json['location'] as Map<String, dynamic>),
    delivery: OrderDeliveryDto.fromJson(json['delivery'] as Map<String, dynamic>),
    lines: (json['lines'] as List).map((line) => OrderLineDto.fromJson(line as Map<String, dynamic>)).toList(),
    subtotal: MoneyDto.fromJson(json['subtotal'] as Map<String, dynamic>),
    deliveryFee: MoneyDto.fromJson(json['deliveryFee'] as Map<String, dynamic>),
    serviceFee: MoneyDto.fromJson(json['commission'] as Map<String, dynamic>),
    total: MoneyDto.fromJson(json['total'] as Map<String, dynamic>),
    placedAt: DateTime.parse(json['placedAt'] as String),
    paidAt: readOptionalTime(json['paidAt']),
    acceptedAt: readOptionalTime(json['acceptedAt']),
    preparingAt: readOptionalTime(json['preparingAt']),
    readyAt: readOptionalTime(json['readyAt']),
    deliveredAt: readOptionalTime(json['deliveredAt']),
    rejectedAt: readOptionalTime(json['rejectedAt']),
    cancelledAt: readOptionalTime(json['cancelledAt']),
    statusReason: json['statusReason'] as String?,
    paymentDeadline: readOptionalTime(json['paymentDeadline']),
    estimatedArrival: json['estimatedArrival'] == null
        ? null
        : ArrivalWindowDto.fromJson(json['estimatedArrival'] as Map<String, dynamic>),
    expediteRequestedAt: readOptionalTime(json['expediteRequestedAt']),
    discounts: ((json['discounts'] as List?) ?? const [])
        .map((line) => DiscountLineDto.fromJson(line as Map<String, dynamic>))
        .toList(),
  );

  final String id;
  final String reference;
  final OrderStatus status;
  final OrderBusinessDto business;
  final OrderLocationDto location;
  final OrderDeliveryDto delivery;
  final List<OrderLineDto> lines;
  final MoneyDto subtotal;
  final MoneyDto deliveryFee;
  final MoneyDto serviceFee;
  final MoneyDto total;
  final DateTime placedAt;
  final DateTime? paidAt;
  final DateTime? acceptedAt;
  final DateTime? preparingAt;
  final DateTime? readyAt;
  final DateTime? deliveredAt;
  final DateTime? rejectedAt;
  final DateTime? cancelledAt;
  final String? statusReason;
  final DateTime? paymentDeadline;
  final ArrivalWindowDto? estimatedArrival;
  final DateTime? expediteRequestedAt;
  final List<DiscountLineDto> discounts;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  bool get awaitsPayment => status == OrderStatus.pendingPayment && paymentDeadline != null;
}
