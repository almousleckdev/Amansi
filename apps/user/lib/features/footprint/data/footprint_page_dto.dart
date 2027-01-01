import 'package:amansi_network/amansi_network.dart';

import 'footprint_entry_dto.dart';

class FootprintPageDto extends ApiPage<FootprintEntryDto> {
  const FootprintPageDto({required super.items, required super.page, required super.size, required super.total});

  FootprintPageDto.fromJson(Map<String, dynamic> json) : super.fromJson(json, FootprintEntryDto.fromJson);
}
