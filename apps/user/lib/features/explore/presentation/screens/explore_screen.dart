import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/data/category_icon.dart';
import '../providers/explore_categories_provider.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  String _sectionTitle(AppLocalizations l10n, String kind) => switch (kind) {
    'CUISINE' => l10n.cuisineCategoriesTitle,
    'DIETARY' => l10n.dietaryCategoriesTitle,
    _ => l10n.tagCategoriesTitle,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sections = ref.watch(exploreCategoriesProvider);

    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      body: Column(
        children: [
          ColoredBox(
            color: AmansiColors.surface,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AmansiSpacing.m,
                  AmansiSpacing.s,
                  AmansiSpacing.m,
                  AmansiSpacing.m,
                ),
                child: AmansiSearchBar(
                  hintText: l10n.searchRestaurantOrDishHint,
                  readOnly: true,
                  onTap: () =>
                      showAmansiMessage(context, l10n.searchComingSoonMessage),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AmansiSpacing.m),
              child: sections.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator.adaptive()),
                error: (error, _) => ErrorRetryView(
                  error: error,
                  onRetry: () => ref.invalidate(exploreCategoriesProvider),
                ),
                data: (items) => items.isEmpty
                    ? Center(child: Text(l10n.allCategoriesEmptyMessage))
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, sectionIndex) {
                          final section = items[sectionIndex];
                          return Container(
                            margin: const EdgeInsets.only(
                              bottom: AmansiSpacing.m,
                            ),
                            padding: const EdgeInsets.all(AmansiSpacing.m),
                            decoration: BoxDecoration(
                              color: AmansiColors.surface,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _sectionTitle(l10n, section.kind),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: AmansiSpacing.m),
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 5,
                                        mainAxisExtent: 100,
                                      ),
                                  itemCount: section.categories.length,
                                  itemBuilder: (context, index) {
                                    final category = section.categories[index];
                                    return AmansiCategoryTile(
                                      icon: categoryIconFor(category.name),
                                      label: category.name,
                                      onTap: () => showAmansiMessage(
                                        context,
                                        l10n.categoryComingSoonMessage,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
