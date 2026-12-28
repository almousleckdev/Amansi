import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../addresses/presentation/providers/current_device_location_provider.dart';
import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/category_dto.dart';
import '../providers/category_children_provider.dart';
import '../providers/category_storefront_list_provider.dart';
import '../widgets/results_message.dart';
import '../widgets/storefront_card_list.dart';
import '../widgets/subcategory_chips.dart';

class CategoryBrowseScreen extends ConsumerStatefulWidget {
  const CategoryBrowseScreen({super.key, required this.category});

  final CategoryDto category;

  @override
  ConsumerState<CategoryBrowseScreen> createState() => _CategoryBrowseScreenState();
}

class _CategoryBrowseScreenState extends ConsumerState<CategoryBrowseScreen> {
  String? _subcategoryId;

  String get _browsedId => _subcategoryId ?? widget.category.id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final subcategories = ref.watch(categoryChildrenProvider(widget.category.id)).valueOrNull ?? const [];
    final results = ref.watch(categoryStorefrontListProvider(_browsedId));
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: widget.category.name),
      body: AmansiRefreshableList(
        onRefresh: () => refreshOrExplain(context, () async {
          await ref.read(currentDeviceLocationProvider.notifier).refresh();
          ref.invalidate(categoryStorefrontListProvider(_browsedId));
          await ref.read(categoryStorefrontListProvider(_browsedId).future);
        }),
        padding: const EdgeInsets.only(top: AmansiSpacing.m, bottom: AmansiSpacing.xl),
        children: [
          if (subcategories.isNotEmpty) ...[
            SubcategoryChips(
              allLabel: l10n.categoryAllSubcategories,
              subcategories: subcategories,
              selectedId: _subcategoryId,
              onSelected: (id) => setState(() => _subcategoryId = id),
            ),
            const SizedBox(height: AmansiSpacing.m),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
            child: results.whenKeepingData(
              loading: () => const Column(children: [ShimmerCard(), ShimmerCard()]),
              error: (error, _) => ErrorRetryView(
                error: error,
                onRetry: () => ref.invalidate(categoryStorefrontListProvider(_browsedId)),
              ),
              data: (locations) => locations.isEmpty
                  ? ResultsMessage(text: l10n.noRestaurantsInCategoryMessage)
                  : StorefrontCardList(locations: locations),
            ),
          ),
        ],
      ),
    );
  }
}
