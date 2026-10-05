import '../../../core/money/money_dto.dart';

enum OrderStatus {
  pendingPayment('PENDING_PAYMENT'),
  placed('PLACED'),
  accepted('ACCEPTED'),
  rejected('REJECTED'),
  preparing('PREPARING'),
  readyForPickup('READY_FOR_PICKUP'),
  delivered('DELIVERED'),
  cancelled('CANCELLED');

  const OrderStatus(this.apiValue);

  final String apiValue;

  static OrderStatus parse(String value) => values.firstWhere((status) => status.apiValue == value);

  bool get isClosed => this == rejected || this == cancelled;

  bool get isInProgress => !isClosed && this != delivered;

  bool get isActive => this == placed || this == accepted || this == preparing || this == readyForPickup;

  bool get canBeCancelledByCustomer => this == pendingPayment || this == placed;
}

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
    paidAt: _optionalTime(json['paidAt']),
    acceptedAt: _optionalTime(json['acceptedAt']),
    preparingAt: _optionalTime(json['preparingAt']),
    readyAt: _optionalTime(json['readyAt']),
    deliveredAt: _optionalTime(json['deliveredAt']),
    rejectedAt: _optionalTime(json['rejectedAt']),
    cancelledAt: _optionalTime(json['cancelledAt']),
    statusReason: json['statusReason'] as String?,
    paymentDeadline: _optionalTime(json['paymentDeadline']),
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

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  bool get awaitsPayment => status == OrderStatus.pendingPayment && paymentDeadline != null;
}

class OrderBusinessDto {
  const OrderBusinessDto({required this.id, required this.displayName, this.logoUrl});

  factory OrderBusinessDto.fromJson(Map<String, dynamic> json) => OrderBusinessDto(
    id: json['id'] as String,
    displayName: json['displayName'] as String,
    logoUrl: json['logoUrl'] as String?,
  );

  final String id;
  final String displayName;
  final String? logoUrl;
}

class OrderLocationDto {
  const OrderLocationDto({required this.id, required this.name, this.latitude, this.longitude, this.phoneNumber});

  factory OrderLocationDto.fromJson(Map<String, dynamic> json) => OrderLocationDto(
    id: json['id'] as String,
    name: json['name'] as String,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    phoneNumber: json['phoneNumber'] as String?,
  );

  final String id;
  final String name;
  final double? latitude;
  final double? longitude;
  final String? phoneNumber;
}

class OrderDeliveryDto {
  const OrderDeliveryDto({
    required this.latitude,
    required this.longitude,
    required this.landmark,
    this.label,
    this.note,
    required this.distanceMeters,
    this.recipientName,
    this.recipientPhone,
    this.street,
    this.neighborhood,
    this.city,
    this.buildingDetails,
  });

  factory OrderDeliveryDto.fromJson(Map<String, dynamic> json) => OrderDeliveryDto(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    landmark: json['landmark'] as String,
    label: json['label'] as String?,
    note: json['note'] as String?,
    distanceMeters: (json['distanceMeters'] as num).toInt(),
    recipientName: json['recipientName'] as String?,
    recipientPhone: json['recipientPhone'] as String?,
    street: json['street'] as String?,
    neighborhood: json['neighborhood'] as String?,
    city: json['city'] as String?,
    buildingDetails: json['buildingDetails'] as String?,
  );

  final double latitude;
  final double longitude;
  final String landmark;
  final String? label;
  final String? note;
  final int distanceMeters;
  final String? recipientName;
  final String? recipientPhone;
  final String? street;
  final String? neighborhood;
  final String? city;
  final String? buildingDetails;

  String get fullAddress => [
    landmark,
    buildingDetails,
    street,
    neighborhood,
    city,
  ].whereType<String>().map((part) => part.trim()).where((part) => part.isNotEmpty).join(', ');
}

class OrderLineDto {
  const OrderLineDto({
    required this.id,
    required this.productId,
    required this.productName,
    this.imageUrl,
    required this.options,
    this.optionIds = const [],
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  factory OrderLineDto.fromJson(Map<String, dynamic> json) => OrderLineDto(
    id: json['id'] as String,
    productId: json['productId'] as String,
    productName: json['productName'] as String,
    imageUrl: json['imageUrl'] as String?,
    options: (json['options'] as List).map((option) => (option as Map<String, dynamic>)['name'] as String).toList(),
    optionIds: (json['options'] as List).map((option) => (option as Map<String, dynamic>)['id'] as String).toList(),
    quantity: json['quantity'] as int,
    unitPrice: MoneyDto.fromJson(json['unitPrice'] as Map<String, dynamic>),
    lineTotal: MoneyDto.fromJson(json['lineTotal'] as Map<String, dynamic>),
  );

  final String id;
  final String productId;
  final String productName;
  final String? imageUrl;
  final List<String> options;
  final List<String> optionIds;
  final int quantity;
  final MoneyDto unitPrice;
  final MoneyDto lineTotal;
}

DateTime? _optionalTime(Object? value) => value == null ? null : DateTime.parse(value as String);
