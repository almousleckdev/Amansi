import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/chip_choice.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/data/restaurant_location.dart';
import '../../../restaurant/presentation/providers/locations_provider.dart';
import '../../data/promotion_audience.dart';
import '../drafts/promotion_draft.dart';
import '../words/audience_words.dart';
import 'free_text_field.dart';

class PromotionSection extends ConsumerWidget {
  const PromotionSection({super.key, required this.draft});

  final PromotionDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locations = ref.watch(locationsProvider).valueOrNull ?? const <RestaurantLocation>[];
    return ApplicationSection(
      title: l10n.offerDetailsSection,
      children: [
        FreeTextField.name(label: l10n.offerNameLabel, hint: l10n.offerNameHint, field: draft.name),
        FreeTextField(label: l10n.offerDescriptionLabel, hint: l10n.offerDescriptionHint, field: draft.description),
        ChipChoice(
          label: l10n.audienceLabel,
          choices: PromotionAudience.values,
          describe: (audience) => audience.label(l10n),
          isSelected: (audience) => audience == draft.audience,
          onSelected: draft.chooseAudience,
        ),
        if (locations.length > 1 || !draft.everywhere)
          ChipChoice(
            label: l10n.scopeLabel,
            choices: const [true, false],
            describe: (everywhere) => everywhere ? l10n.everywhereChoice : l10n.someLocationsChoice,
            isSelected: (everywhere) => everywhere == draft.everywhere,
            onSelected: (everywhere) => draft.chooseEverywhere(everywhere: everywhere),
          ),
        if (!draft.everywhere)
          ChipChoice(
            label: l10n.offerLocationsLabel,
            choices: locations,
            describe: (location) => location.name,
            isSelected: (location) => draft.locationIds.contains(location.id),
            onSelected: (location) => draft.toggleLocation(location.id),
          ),
      ],
    );
  }
}
