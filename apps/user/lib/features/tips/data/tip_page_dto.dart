import 'package:amansi_network/amansi_network.dart';

import 'tip_dto.dart';

class TipPageDto extends ApiPage<TipDto> {
  const TipPageDto({required super.items, required super.page, required super.size, required super.total});

  TipPageDto.fromJson(Map<String, dynamic> json) : super.fromJson(json, TipDto.fromJson);
}
