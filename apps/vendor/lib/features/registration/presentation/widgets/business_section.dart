import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/business_category.dart';
import '../../data/business_type.dart';
import '../business_type_label.dart';
import '../registration_draft.dart';
import '../registration_providers.dart';

class BusinessSection extends ConsumerWidget {
  const BusinessSection({super.key, required this.draft});

  final RegistrationDraft draft;

  Future<void> _chooseType(BuildContext context, List<BusinessCategory> categories) async {
    final l10n = AppLocalizations.of(context);
    final chosen = await showAmansiChoiceSheet(
      context: context,
      title: l10n.businessTypeHint,
      cancelLabel: l10n.cancelAction,
      choices: [
        for (final type in BusinessType.values) AmansiChoice(value: type, label: businessTypeLabel(l10n, type)),
      ],
    );
    if (chosen != null && context.mounted) draft.chooseType(chosen, categories);
  }

  Future<void> _chooseCategory(BuildContext context, List<BusinessCategory> categories) async {
    final l10n = AppLocalizations.of(context);
    final chosen = await showAmansiChoiceSheet(
      context: context,
      title: l10n.mainCategoryHint,
      cancelLabel: l10n.cancelAction,
      choices: [for (final category in categories) AmansiChoice(value: category, label: category.name)],
    );
    if (chosen != null && context.mounted) draft.chooseCategory(chosen);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final answer = ref.watch(businessCategoriesProvider);
    final categories = answer.valueOrNull ?? const <BusinessCategory>[];
    final type = draft.type;
    final problems = ApplicationFieldProblems.of(context, shown: draft.problemsShown);
    final failed = answer.hasError && !answer.isLoading;
    final offered = RegistrationDraft.categoriesFor(type, categories);
    final asksCategory = failed || (type != null && (draft.category == null || offered.length > 1));
    final specialities = draft.category?.descendants ?? const <BusinessCategory>[];
    return ApplicationSection(
      title: l10n.businessSectionTitle,
      children: [
        ApplicationTextField(
          controller: draft.displayName,
          hint: l10n.displayNameHint,
          error: problems.text(draft.displayName.text),
        ),
        ApplicationTextField(
          controller: draft.legalName,
          hint: l10n.legalNameHint,
          error: problems.text(draft.legalName.text),
        ),
        ApplicationTextField(
          controller: draft.phone,
          hint: l10n.businessPhoneHint,
          keyboardType: TextInputType.phone,
          inputFormatters: const [MaliPhoneInputFormatter()],
          error: draft.phoneIsWrong ? l10n.businessPhoneInvalid : problems.text(draft.phone.text),
        ),
        ApplicationTextField(
          controller: draft.email,
          hint: l10n.businessEmailHint,
          keyboardType: TextInputType.emailAddress,
          error: draft.emailIsWrong ? l10n.businessEmailInvalid : problems.text(draft.email.text),
        ),
        ApplicationChoiceField(
          hint: l10n.businessTypeHint,
          value: type == null ? null : businessTypeLabel(l10n, type),
          error: problems.choice(type),
          onTap: () => _chooseType(context, categories),
        ),
        if (asksCategory)
          ApplicationChoiceField(
            hint: l10n.mainCategoryHint,
            value: draft.category?.name,
            error: failed ? l10n.categoriesUnavailable : problems.choice(draft.category),
            onTap: failed
                ? () => ref.invalidate(businessCategoriesProvider)
                : categories.isEmpty
                ? null
                : () => _chooseCategory(context, offered),
          ),
        if (specialities.isNotEmpty)
          ApplicationLabel(
            label: l10n.specialitiesLabel,
            child: Wrap(
              spacing: AmansiSpacing.s,
              runSpacing: AmansiSpacing.s,
              children: [
                for (final category in specialities)
                  AmansiFilterChip(
                    label: category.name,
                    selected: draft.otherCategoryIds.contains(category.id),
                    onTap: () => draft.toggleOtherCategory(category.id),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
