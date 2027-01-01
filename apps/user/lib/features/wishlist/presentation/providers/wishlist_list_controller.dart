import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../remembered/presentation/remembered_list_controller.dart';
import '../../data/wishlist_entry_dto.dart';
import '../../data/wishlist_page_dto.dart';

class WishlistListController extends RememberedListController<WishlistEntryDto> {
  @override
  Future<WishlistPageDto> pageNear(int page, {double? latitude, double? longitude}) =>
      ref.read(wishlistRepositoryProvider).page(page: page, latitude: latitude, longitude: longitude);

  @override
  Future<void> forget(String businessId) => ref.read(wishlistRepositoryProvider).remove(businessId);
}

final wishlistListProvider = AsyncNotifierProvider.autoDispose<WishlistListController, PagedList<WishlistEntryDto>>(
  WishlistListController.new,
);
