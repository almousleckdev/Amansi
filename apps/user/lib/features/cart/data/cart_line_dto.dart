import '../../../core/money/money_dto.dart';
import 'cart_option_dto.dart';

class CartLineDto {
  const CartLineDto({
    required this.id,
    required this.productId,
    this.productName,
    this.imageUrl,
    required this.options,
    required this.quantity,
    required this.unitPrice,
    this.currentUnitPrice,
    required this.priceChanged,
    this.lineTotal,
    required this.available,
  });

  factory CartLineDto.fromJson(Map<String, dynamic> json) => CartLineDto(
        id: json['id'] as String,
        productId: json['productId'] as String,
        productName: json['productName'] as String?,
        imageUrl: json['imageUrl'] as String?,
        options: (json['options'] as List)
            .map((option) => CartOptionDto.fromJson(option as Map<String, dynamic>))
            .toList(),
        quantity: json['quantity'] as int,
        unitPrice: MoneyDto.fromJson(json['unitPrice'] as Map<String, dynamic>),
        currentUnitPrice: MoneyDto.tryFromJson(json['currentUnitPrice']),
        priceChanged: json['priceChanged'] as bool,
        lineTotal: MoneyDto.tryFromJson(json['lineTotal']),
        available: json['available'] as bool,
      );

  final String id;
  final String productId;
  final String? productName;
  final String? imageUrl;
  final List<CartOptionDto> options;
  final int quantity;
  final MoneyDto unitPrice;
  final MoneyDto? currentUnitPrice;
  final bool priceChanged;
  final MoneyDto? lineTotal;
  final bool available;
}
