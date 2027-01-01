import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/tip_dto.dart';
import '../../data/tip_page_dto.dart';

class TipHistoryController extends PagedListController<TipDto> {
  @override
  Future<TipPageDto> loadPage(int page) => ref.read(tipRepositoryProvider).history(page: page);

  @override
  Object idOf(TipDto item) => item.id;
}

final tipHistoryProvider = AsyncNotifierProvider.autoDispose<TipHistoryController, PagedList<TipDto>>(
  TipHistoryController.new,
);
