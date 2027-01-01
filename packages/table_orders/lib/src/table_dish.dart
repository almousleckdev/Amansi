import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class TableDish {
  const TableDish({
    required this.name,
    required this.options,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    this.imageUrl,
  });

  factory TableDish.fromJson(Map<String, dynamic> json) => TableDish(
    name: json['productName'] as String,
    imageUrl: json['imageUrl'] as String?,
    options: [
      for (final option in json['options'] as List<dynamic>) (option as Map<String, dynamic>)['name'] as String,
    ],
    quantity: (json['quantity'] as num).toInt(),
    unitPrice: MoneyDto.fromJson(json['unitPrice'] as Map<String, dynamic>),
    total: MoneyDto.fromJson(json['lineTotal'] as Map<String, dynamic>),
  );

  final String name;
  final String? imageUrl;
  final List<String> options;
  final int quantity;
  final MoneyDto unitPrice;
  final MoneyDto total;
}
