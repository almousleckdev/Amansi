import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../promotions/presentation/promotion_label.dart';
import '../../../restaurant/presentation/open_restaurant.dart';
import '../../data/loyalty_gift_dto.dart';

class LoyaltyGiftCard extends StatelessWidget {
  const LoyaltyGiftCard({super.key, required this.gift});

  final LoyaltyGiftDto gift;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locationId = gift.locationId;
    return AmansiCouponCard(
      value: '1',
      unit: l10n.loyaltyGiftUnit,
      title: gift.dishName,
      detail: gift.businessName,
      footer: l10n.loyaltyGiftUntil(lastDayLabel(gift.expiresAt, Localizations.localeOf(context).languageCode)),
      tag: l10n.loyaltyGiftReady,
      onTap: locationId == null ? null : () => openRestaurant(context, locationId),
    );
  }
}
