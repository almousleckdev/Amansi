import 'package:flutter/widgets.dart';

import '../../data/campaign_details.dart';
import 'offer_draft.dart';

class CampaignDraft extends OfferDraft {
  CampaignDraft({required super.now}) : super(usualLength: _usualLength) {
    name = addField(null);
    objective = addField(null);
    budget = addField(null);
    markSaved();
  }

  static const _usualLength = Duration(days: 7);

  late final TextEditingController name;
  late final TextEditingController objective;
  late final TextEditingController budget;

  @override
  CampaignDetails get details => CampaignDetails(
    name: name.text.trim(),
    period: period,
    objective: OfferDraft.textOf(objective),
    budget: OfferDraft.amountOf(budget),
  );

  @override
  bool get isComplete => super.isComplete && name.text.trim().isNotEmpty && !OfferDraft.isZero(budget);
}
