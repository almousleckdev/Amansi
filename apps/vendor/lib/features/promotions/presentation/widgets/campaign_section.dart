import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../drafts/campaign_draft.dart';
import '../words/offer_amount.dart';
import 'free_text_field.dart';
import 'limit_field.dart';

class CampaignSection extends StatelessWidget {
  const CampaignSection({super.key, required this.draft});

  final CampaignDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ApplicationSection(
      title: l10n.offerDetailsSection,
      children: [
        FreeTextField.name(label: l10n.campaignNameLabel, hint: l10n.campaignNameHint, field: draft.name),
        FreeTextField(label: l10n.campaignObjectiveLabel, hint: l10n.campaignObjectiveHint, field: draft.objective),
        LimitField(label: l10n.offerBudgetLabel, field: draft.budget, unit: offerCurrencySymbol),
        MutedNote(l10n.noCampaignsMessage),
      ],
    );
  }
}
