import '../../../core/money/money_dto.dart';

class CartDto {
  const CartDto({
    this.location,
    required this.lines,
    required this.subtotal,
    required this.canOrder,
    this.cannotOrderReason,
  });

  factory CartDto.fromJson(Map<String, dynamic> json) => CartDto(
        location: json['location'] == null
            ? null
            : CartLocationDto.fromJson(json['location'] as Map<String, dynamic>),
        lines: (json['lines'] as List)
            .map((line) => CartLineDto.fromJson(line as Map<String, dynamic>))
            .toList(),
        subtotal: MoneyDto.fromJson(json['subtotal'] as Map<String, dynamic>),
        canOrder: json['canOrder'] as bool,
        cannotOrderReason: json['cannotOrderReason'] as String?,
      );

  final CartLocationDto? location;
  final List<CartLineDto> lines;
  final MoneyDto subtotal;
  final bool canOrder;
  final String? cannotOrderReason;

  bool get isEmpty => lines.isEmpty;

  int get lineCount => lines.length;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);
}

class CartLocationDto {
  const CartLocationDto({required this.id, required this.name, required this.businessDisplayName});

  factory CartLocationDto.fromJson(Map<String, dynamic> json) => CartLocationDto(
        id: json['id'] as String,
        name: json['name'] as String,
        businessDisplayName: json['businessDisplayName'] as String,
      );

  final String id;
  final String name;
  final String businessDisplayName;
}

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
        currentUnitPrice: _optionalMoney(json['currentUnitPrice']),
        priceChanged: json['priceChanged'] as bool,
        lineTotal: _optionalMoney(json['lineTotal']),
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

class CartOptionDto {
  const CartOptionDto({required this.id, this.name});

  factory CartOptionDto.fromJson(Map<String, dynamic> json) =>
      CartOptionDto(id: json['id'] as String, name: json['name'] as String?);

  final String id;
  final String? name;
}

MoneyDto? _optionalMoney(Object? json) =>
    json == null ? null : MoneyDto.fromJson(json as Map<String, dynamic>);
