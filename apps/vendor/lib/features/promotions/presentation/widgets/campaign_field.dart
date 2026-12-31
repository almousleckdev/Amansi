import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/offer.dart';
import '../drafts/discount_draft.dart';
import '../providers/open_campaigns_provider.dart';

class CampaignField extends ConsumerWidget {
  const CampaignField({super.key, required this.draft});

  static const _none = '';

  final DiscountDraft draft;

  Future<void> _choose(BuildContext context, List<Offer> campaigns) async {
    final l10n = AppLocalizations.of(context);
    final chosen = await showAmansiChoiceSheet(
      context: context,
      title: l10n.offerCampaignLabel,
      cancelLabel: l10n.cancelAction,
      choices: [
        AmansiChoice(value: _none, label: l10n.noCampaignChoice),
        for (final campaign in campaigns) AmansiChoice(value: campaign.record.id, label: campaign.title),
      ],
    );
    if (chosen != null && context.mounted) draft.chooseCampaign(chosen == _none ? null : chosen);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final answer = ref.watch(openCampaignsProvider);
    final campaigns = answer.valueOrNull ?? const <Offer>[];
    final failed = answer.hasError && !answer.isLoading;
    final chosen = campaigns.where((campaign) => campaign.record.id == draft.campaignId).firstOrNull;
    return ApplicationLabel(
      label: l10n.offerCampaignLabel,
      child: ApplicationChoiceField(
        hint: l10n.noCampaignChoice,
        value: draft.campaignId == null ? null : chosen?.title ?? l10n.currentCampaignChoice,
        error: failed ? l10n.campaignsUnavailable : null,
        onTap: failed ? () => ref.invalidate(openCampaignsProvider) : () => _choose(context, campaigns),
      ),
    );
  }
}
