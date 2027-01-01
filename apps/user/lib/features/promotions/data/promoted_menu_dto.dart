import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'promoted_restaurant_dto.dart';

class PromotedMenuDto {
  const PromotedMenuDto({required this.restaurant, required this.kind, required this.value, this.minimumOrder});

  factory PromotedMenuDto.fromJson(Map<String, dynamic> json) => PromotedMenuDto(
    restaurant: PromotedRestaurantDto.fromJson(json['restaurant'] as Map<String, dynamic>),
    kind: DiscountKind.fromApi(json['kind'] as String),
    value: (json['value'] as num).toInt(),
    minimumOrder: (json['minimumOrder'] as num?)?.toInt(),
  );

  final PromotedRestaurantDto restaurant;
  final DiscountKind kind;
  final int value;
  final int? minimumOrder;
}
