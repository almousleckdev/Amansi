import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class DishPricePromotionDto {
  const DishPricePromotionDto({required this.price, required this.kind, required this.value, required this.until});

  factory DishPricePromotionDto.fromJson(Map<String, dynamic> json) => DishPricePromotionDto(
    price: MoneyDto.fromJson(json['price'] as Map<String, dynamic>),
    kind: DiscountKind.fromApi(json['kind'] as String),
    value: (json['value'] as num).toInt(),
    until: DateTime.parse(json['until'] as String),
  );

  final MoneyDto price;
  final DiscountKind kind;
  final int value;
  final DateTime until;

  bool get lowersPrice => kind != DiscountKind.oneFree;
}
