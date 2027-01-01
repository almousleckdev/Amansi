import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/transaction_dto.dart';
import '../../data/transaction_page_dto.dart';

class TransactionListController extends PagedListController<TransactionDto> {
  @override
  Future<TransactionPageDto> loadPage(int page) =>
      ref.read(earningsRepositoryProvider).transactions(page: page, size: PagedListController.pageSize);

  @override
  Object idOf(TransactionDto item) => item.id;
}

final transactionListProvider = AsyncNotifierProvider.autoDispose<TransactionListController, PagedList<TransactionDto>>(
  TransactionListController.new,
);
