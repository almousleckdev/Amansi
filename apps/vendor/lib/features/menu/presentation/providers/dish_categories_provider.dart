import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/dish_category.dart';

final dishCategoriesProvider = FutureProvider.autoDispose<List<DishCategory>>(
  (ref) => ref.watch(menuRepositoryProvider).categories(),
);
