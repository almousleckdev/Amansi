import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../core/json/json_list_reader.dart';
import 'promoted_dish_dto.dart';

class NearbyPromotionsDto {
  const NearbyPromotionsDto({required this.nearby, required this.lowPrices, this.lowPriceLimit});

  factory NearbyPromotionsDto.fromJson(Map<String, dynamic> json) => NearbyPromotionsDto(
    nearby: readObjectList(json['nearby'], PromotedDishDto.fromJson),
    lowPrices: readObjectList(json['lowPrices'], PromotedDishDto.fromJson),
    lowPriceLimit: MoneyDto.tryFromJson(json['lowPriceLimit']),
  );

  static const none = NearbyPromotionsDto(nearby: [], lowPrices: []);

  final List<PromotedDishDto> nearby;
  final List<PromotedDishDto> lowPrices;
  final MoneyDto? lowPriceLimit;
}
