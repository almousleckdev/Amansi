import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';

final dishCategoriesProvider = FutureProvider.autoDispose<List<MenuCategory>>(
  (ref) => ref.watch(menuRepositoryProvider).categories(),
);
