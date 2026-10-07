import '../../../core/money/money_dto.dart';

class BookingItemDto {
  const BookingItemDto({
    required this.productId,
    required this.productName,
    this.imageUrl,
    required this.optionIds,
    required this.optionNames,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  factory BookingItemDto.fromJson(Map<String, dynamic> json) => BookingItemDto(
        productId: json['productId'] as String,
        productName: json['productName'] as String,
        imageUrl: json['imageUrl'] as String?,
        optionIds: _optionField(json, 'id'),
        optionNames: _optionField(json, 'name'),
        quantity: (json['quantity'] as num).toInt(),
        unitPrice: MoneyDto.fromJson(json['unitPrice'] as Map<String, dynamic>),
        lineTotal: MoneyDto.fromJson(json['lineTotal'] as Map<String, dynamic>),
      );

  static List<String> _optionField(Map<String, dynamic> json, String field) =>
      (json['options'] as List).map((option) => (option as Map<String, dynamic>)[field] as String).toList();

  final String productId;
  final String productName;
  final String? imageUrl;
  final List<String> optionIds;
  final List<String> optionNames;
  final int quantity;
  final MoneyDto unitPrice;
  final MoneyDto lineTotal;
}
