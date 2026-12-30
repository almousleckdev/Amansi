import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class OrderLine {
  const OrderLine({
    required this.productName,
    required this.options,
    required this.quantity,
    required this.lineTotal,
    this.imageUrl,
  });

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    productName: json['productName'] as String,
    imageUrl: json['imageUrl'] as String?,
    options: [
      for (final option in json['options'] as List<dynamic>) (option as Map<String, dynamic>)['name'] as String,
    ],
    quantity: (json['quantity'] as num).toInt(),
    lineTotal: MoneyDto.fromJson(json['lineTotal'] as Map<String, dynamic>),
  );

  final String productName;
  final String? imageUrl;
  final List<String> options;
  final int quantity;
  final MoneyDto lineTotal;
}
