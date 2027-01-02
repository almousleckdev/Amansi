import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class TableDish {
  const TableDish({
    required this.productId,
    required this.name,
    required this.options,
    required this.optionIds,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    this.imageUrl,
  });

  factory TableDish.fromJson(Map<String, dynamic> json) => TableDish(
    productId: json['productId'] as String,
    name: json['productName'] as String,
    imageUrl: json['imageUrl'] as String?,
    options: [
      for (final option in json['options'] as List<dynamic>) (option as Map<String, dynamic>)['name'] as String,
    ],
    optionIds: [for (final option in json['options'] as List<dynamic>) (option as Map<String, dynamic>)['id'] as String],
    quantity: (json['quantity'] as num).toInt(),
    unitPrice: MoneyDto.fromJson(json['unitPrice'] as Map<String, dynamic>),
    total: MoneyDto.fromJson(json['lineTotal'] as Map<String, dynamic>),
  );

  final String productId;
  final String name;
  final String? imageUrl;
  final List<String> options;
  final List<String> optionIds;
  final int quantity;
  final MoneyDto unitPrice;
  final MoneyDto total;
}
