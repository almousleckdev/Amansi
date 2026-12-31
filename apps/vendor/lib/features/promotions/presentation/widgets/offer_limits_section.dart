import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../drafts/discount_draft.dart';
import '../drafts/promotion_draft.dart';
import '../words/offer_amount.dart';
import 'campaign_field.dart';
import 'limit_field.dart';

class OfferLimitsSection extends StatelessWidget {
  const OfferLimitsSection({super.key, required this.draft});

  final DiscountDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = this.draft;
    return ApplicationSection(
      title: l10n.offerLimitsSection,
      children: [
        LimitField(label: l10n.customerLimitLabel, field: draft.customerLimit),
        LimitField(label: l10n.totalLimitLabel, field: draft.totalLimit),
        if (draft is PromotionDraft)
          LimitField(label: l10n.offerBudgetLabel, field: draft.budget, unit: offerCurrencySymbol),
        CampaignField(draft: draft),
        MutedNote(l10n.approvalNote),
      ],
    );
  }
}
