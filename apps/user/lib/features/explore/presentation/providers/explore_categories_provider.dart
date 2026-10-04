import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../home/data/category_dto.dart';

class ExploreCategorySection {
  const ExploreCategorySection({required this.kind, required this.categories});

  final String kind;
  final List<CategoryDto> categories;
}

class ExploreCategoriesNotifier
    extends AutoDisposeAsyncNotifier<List<ExploreCategorySection>> {
  static const _kinds = ['CUISINE', 'DIETARY', 'TAG'];

  @override
  Future<List<ExploreCategorySection>> build() async {
    final repository = ref.read(categoryRepositoryProvider);
    final results = await Future.wait(_kinds.map(repository.listByKind));
    final sections = <ExploreCategorySection>[];
    for (var i = 0; i < _kinds.length; i++) {
      if (results[i].isNotEmpty) {
        sections.add(
          ExploreCategorySection(kind: _kinds[i], categories: results[i]),
        );
      }
    }
    return sections;
  }
}

final exploreCategoriesProvider =
    AsyncNotifierProvider.autoDispose<
      ExploreCategoriesNotifier,
      List<ExploreCategorySection>
    >(ExploreCategoriesNotifier.new);
