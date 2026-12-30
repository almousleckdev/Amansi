import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dish_category.dart';
import '../../data/menu_section.dart';
import '../dish_draft.dart';
import '../formatting/whole_amount.dart';
import '../providers/dish_categories_provider.dart';

class DishDetailsSection extends ConsumerWidget {
  const DishDetailsSection({super.key, required this.draft, required this.sections});

  static const _descriptionLines = 4;

  final DishDraft draft;
  final List<MenuSection> sections;

  Future<void> _chooseCategory(BuildContext context, List<DishCategory> categories) async {
    final l10n = AppLocalizations.of(context);
    final chosen = await showAmansiChoiceSheet(
      context: context,
      title: l10n.dishCategoryHint,
      cancelLabel: l10n.cancelAction,
      choices: [for (final category in categories) AmansiChoice(value: category.id, label: category.name)],
    );
    if (chosen != null && context.mounted) draft.chooseCategory(chosen);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final answer = ref.watch(dishCategoriesProvider);
    final categories = answer.valueOrNull ?? const <DishCategory>[];
    final failed = answer.hasError && !answer.isLoading;
    return ApplicationSection(
      title: l10n.dishDetailsTitle,
      children: [
        ApplicationLabel(
          label: l10n.dishNameLabel,
          child: ApplicationTextField(
            controller: draft.name,
            hint: l10n.dishNameHint,
            inputFormatters: [LengthLimitingTextInputFormatter(DishDraft.longestName)],
          ),
        ),
        ApplicationLabel(
          label: l10n.dishPriceLabel,
          child: ApplicationTextField(
            controller: draft.price,
            hint: l10n.dishPriceHint,
            keyboardType: TextInputType.number,
            inputFormatters: wholeAmountFormatters,
            unit: MoneyDto.zero(draft.currency).symbol,
          ),
        ),
        ApplicationLabel(
          label: l10n.dishDescriptionLabel,
          child: ApplicationTextField(
            controller: draft.description,
            hint: l10n.dishDescriptionHint,
            maxLines: _descriptionLines,
            inputFormatters: [LengthLimitingTextInputFormatter(DishDraft.longestDescription)],
          ),
        ),
        ApplicationLabel(
          label: l10n.dishCategoryLabel,
          child: ApplicationChoiceField(
            hint: l10n.dishCategoryHint,
            value: categories.where((category) => category.id == draft.categoryId).firstOrNull?.name,
            error: failed ? l10n.categoriesUnavailable : null,
            onTap: failed
                ? () => ref.invalidate(dishCategoriesProvider)
                : categories.isEmpty
                ? null
                : () => _chooseCategory(context, categories),
          ),
        ),
        if (sections.isNotEmpty)
          ApplicationLabel(
            label: l10n.dishSectionsLabel,
            child: Wrap(
              spacing: AmansiSpacing.s,
              runSpacing: AmansiSpacing.s,
              children: [
                for (final section in sections)
                  AmansiFilterChip(
                    label: section.name,
                    selected: draft.sectionIds.contains(section.id),
                    onTap: () => draft.toggleSection(section.id),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
