import 'package:amansi_network/amansi_network.dart';

import 'history_entry_dto.dart';

class HistoryPageDto extends ApiPage<HistoryEntryDto> {
  const HistoryPageDto({required super.items, required super.page, required super.size, required super.total});

  HistoryPageDto.fromJson(Map<String, dynamic> json) : super.fromJson(json, HistoryEntryDto.fromJson);
}
