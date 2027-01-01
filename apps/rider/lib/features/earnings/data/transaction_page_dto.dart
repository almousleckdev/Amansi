import 'package:amansi_network/amansi_network.dart';

import 'transaction_dto.dart';

class TransactionPageDto extends ApiPage<TransactionDto> {
  const TransactionPageDto({required super.items, required super.page, required super.size, required super.total});

  TransactionPageDto.fromJson(Map<String, dynamic> json) : super.fromJson(json, TransactionDto.fromJson);
}
