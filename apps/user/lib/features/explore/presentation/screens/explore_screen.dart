import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/data/category_icon.dart';
import '../../../home/presentation/providers/category_list_provider.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  void _showComingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoryListProvider);

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AppBar(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.exploreTitle),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showComingSoon(context, l10n.searchComingSoonMessage),
              child: IgnorePointer(
                child: AmansiTextField(hintText: l10n.searchRestaurantOrDishHint),
              ),
            ),
            const SizedBox(height: AmansiSpacing.m),
            Expanded(
              child: categories.when(
                loading: () => const Center(child: CircularProgressIndicator.adaptive()),
                error: (error, _) => ErrorRetryView(
                  error: error,
                  onRetry: () => ref.invalidate(categoryListProvider),
                ),
                data: (items) => items.isEmpty
                    ? Center(child: Text(l10n.allCategoriesEmptyMessage))
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final category = items[index];
                          return AmansiCategoryTile(
                            icon: categoryIconFor(category.name),
                            label: category.name,
                            onTap: () =>
                                _showComingSoon(context, l10n.categoryComingSoonMessage),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
