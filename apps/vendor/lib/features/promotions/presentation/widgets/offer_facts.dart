import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/providers/locations_provider.dart';
import '../../data/campaign.dart';
import '../../data/coupon.dart';
import '../../data/discount_offer.dart';
import '../../data/offer.dart';
import '../../data/promotion.dart';
import '../words/audience_words.dart';
import '../words/offer_amount.dart';
import '../words/promotion_words.dart';

class OfferFacts extends ConsumerWidget {
  const OfferFacts({super.key, required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    String moment(DateTime time) => DateFormat.yMMMd(l10n.localeName).add_Hm().format(time.toLocal());
    String amount(int? value, String none) => value == null ? none : offerAmount(value, l10n.localeName);
    String count(int? value) => value == null ? l10n.noLimit : '$value';
    String places(List<String> ids) {
      final locations = ref.watch(locationsProvider).valueOrNull ?? const [];
      final names = locations.where((location) => ids.contains(location.id)).map((location) => location.name);
      return names.isEmpty ? l10n.someLocationsChoice : names.join(', ');
    }

    final offer = this.offer;
    final facts = [
      (l10n.offerStartFact, moment(offer.period.start)),
      (l10n.offerEndFact, moment(offer.period.end)),
      if (offer is DiscountOffer) ...[
        (l10n.minimumOrderLabel, amount(offer.discount.minimumOrder, l10n.noMinimum)),
        if (offer.discount.maxDiscount case final most?) (l10n.maxDiscountLabel, amount(most, l10n.noLimit)),
        (l10n.customerLimitLabel, count(offer.details.customerLimit)),
        (l10n.totalLimitLabel, count(offer.details.totalLimit)),
      ],
      if (offer is Promotion) ...[
        (l10n.promotedDishesFact, offer.details.selection.describe(l10n)),
        if (offer.details.hours case final hours?) (l10n.promotionHoursSection, hours.describe(context)),
        (l10n.audienceLabel, offer.details.audience.label(l10n)),
        (
          l10n.scopeLabel,
          offer.details.locationIds.isEmpty ? l10n.everywhereChoice : places(offer.details.locationIds),
        ),
        (l10n.offerBudgetFact, amount(offer.details.budget, l10n.noLimit)),
      ],
      if (offer is Coupon) (l10n.couponListedTitle, offer.details.listed ? l10n.yesAnswer : l10n.noAnswer),
      if (offer is Campaign) (l10n.offerBudgetFact, amount(offer.details.budget, l10n.noLimit)),
    ];
    return Column(
      children: [for (final (label, value) in facts) AmansiFactRow(label: label, value: value)],
    );
  }
}
