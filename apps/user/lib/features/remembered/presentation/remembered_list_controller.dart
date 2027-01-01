import 'package:amansi_network/amansi_network.dart';

import '../../addresses/presentation/providers/browsing_location_provider.dart';
import '../data/remembered_restaurant_dto.dart';

abstract class RememberedListController<T extends RememberedRestaurantDto> extends PagedListController<T> {
  Future<ApiPage<T>> pageNear(int page, {double? latitude, double? longitude});

  Future<void> forget(String businessId);

  @override
  Future<PagedList<T>> build() {
    ref.watch(browsingLocationProvider.future).ignore();
    return super.build();
  }

  @override
  Future<ApiPage<T>> loadPage(int page) async {
    final position = (await ref.read(browsingLocationProvider.future)).position;
    return pageNear(page, latitude: position?.latitude, longitude: position?.longitude);
  }

  @override
  Object idOf(T item) => item.businessId;

  Future<void> remove(String businessId) =>
      changeAtOnce((list) => list.without((item) => item.businessId == businessId), () => forget(businessId));
}
