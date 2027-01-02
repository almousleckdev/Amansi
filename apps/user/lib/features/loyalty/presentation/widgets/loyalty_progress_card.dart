import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/open_restaurant.dart';
import '../../data/loyalty_card_dto.dart';

class LoyaltyProgressCard extends StatelessWidget {
  const LoyaltyProgressCard({super.key, required this.card});

  final LoyaltyCardDto card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final locationId = card.locationId;
    final content = AmansiStampCard(
      title: card.businessName,
      countLabel: l10n.loyaltyCount(card.visits, card.visitsNeeded),
      stamps: card.visits,
      stampsNeeded: card.visitsNeeded,
      goal: l10n.loyaltyVisitsLeft(card.visitsLeft, card.dishName),
      conditions: card.minimum.amountMinorUnits > 0
          ? l10n.loyaltyConditions(card.minimum.format(localeName))
          : l10n.loyaltyOneVisitADay,
    );
    return locationId == null
        ? content
        : AmansiTappable(onTap: () => openRestaurant(context, locationId), child: content);
  }
}
