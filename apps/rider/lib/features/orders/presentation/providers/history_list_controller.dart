import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../dispatch/data/history_entry_dto.dart';
import '../../../dispatch/data/history_outcome.dart';
import '../../../dispatch/data/history_page_dto.dart';

class HistoryListController extends PagedListController<HistoryEntryDto> {
  HistoryListController(this.outcome);

  final HistoryOutcome outcome;

  @override
  Future<HistoryPageDto> loadPage(int page) =>
      ref.read(dispatchRepositoryProvider).history(outcome, page: page, size: PagedListController.pageSize);

  @override
  Object idOf(HistoryEntryDto item) => item.deliveryId;

  Future<void> remove(String deliveryId) => change(
    () => ref.read(dispatchRepositoryProvider).removeFromHistory(deliveryId),
    (list) => list.without((entry) => entry.deliveryId == deliveryId),
  );
}

final _providers = {
  for (final outcome in HistoryOutcome.values)
    outcome: AsyncNotifierProvider.autoDispose<HistoryListController, PagedList<HistoryEntryDto>>(
      () => HistoryListController(outcome),
    ),
};

AutoDisposeAsyncNotifierProvider<HistoryListController, PagedList<HistoryEntryDto>> historyListProvider(
  HistoryOutcome outcome,
) => _providers[outcome]!;
