import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/category_dto.dart';

class CategoryListNotifier extends AutoDisposeAsyncNotifier<List<CategoryDto>> {
  @override
  Future<List<CategoryDto>> build() {
    return ref.read(categoryRepositoryProvider).listTopLevelCategories();
  }
}

final categoryListProvider =
    AsyncNotifierProvider.autoDispose<CategoryListNotifier, List<CategoryDto>>(
  CategoryListNotifier.new,
);
