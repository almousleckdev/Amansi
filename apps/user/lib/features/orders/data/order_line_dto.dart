import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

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
