import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../restaurant/data/restaurant_menu_dto.dart';

final tableMenuProvider = FutureProvider.autoDispose.family<RestaurantMenuDto, String>(
  (ref, locationId) => ref.read(storefrontRepositoryProvider).fetchMenu(locationId),
);
