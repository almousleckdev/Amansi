import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/category_dto.dart';

final categoryChildrenProvider = FutureProvider.autoDispose.family<List<CategoryDto>, String>((ref, parentId) {
  return ref.read(categoryRepositoryProvider).listChildren(parentId);
});
