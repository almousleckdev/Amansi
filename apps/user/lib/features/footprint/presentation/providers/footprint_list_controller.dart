import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../remembered/presentation/remembered_list_controller.dart';
import '../../data/footprint_entry_dto.dart';
import '../../data/footprint_page_dto.dart';

class FootprintListController extends RememberedListController<FootprintEntryDto> {
  @override
  Future<FootprintPageDto> pageNear(int page, {double? latitude, double? longitude}) =>
      ref.read(footprintRepositoryProvider).page(page: page, latitude: latitude, longitude: longitude);

  @override
  Future<void> forget(String businessId) => ref.read(footprintRepositoryProvider).remove(businessId);

  Future<void> clear() => changeAtOnce((_) => PagedList.none(), ref.read(footprintRepositoryProvider).clear);
}

final footprintListProvider = AsyncNotifierProvider.autoDispose<FootprintListController, PagedList<FootprintEntryDto>>(
  FootprintListController.new,
);
