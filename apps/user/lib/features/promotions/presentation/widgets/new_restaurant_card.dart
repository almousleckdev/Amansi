import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/open_restaurant.dart';
import '../../data/location_offers_dto.dart';
import '../../data/new_restaurant_dto.dart';
import '../new_restaurant_words.dart';
import '../promotion_label.dart';

class NewRestaurantCard extends StatelessWidget {
  const NewRestaurantCard({super.key, required this.restaurant, required this.offers, required this.now});

  static const _muted = TextStyle(fontSize: 13, color: AmansiColors.textMuted);

  final NewRestaurantDto restaurant;
  final LocationOffersDto offers;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final location = restaurant.location;
    final offer = bestOfferLine(l10n, offers, localeName);
    final since = location.newSince;
    return AmansiTappable(
      onTap: () => openRestaurant(context, location.id),
      child: AmansiSectionCard(
        child: Column(
          spacing: AmansiSpacing.s + AmansiSpacing.xs,
          children: [
            Row(
              children: [
                AmansiTaggedImage(
                  url: location.businessCoverImageUrl ?? location.businessLogoUrl,
                  size: 96,
                  tag: l10n.newTag,
                  borderRadius: 10,
                ),
                const SizedBox(width: AmansiSpacing.s + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        location.businessDisplayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      Text(newRestaurantPlace(restaurant, localeName), style: _muted),
                      if (since != null) Text(l10n.onNaddinaSince(now.difference(since).inDays), style: _muted),
                      Text(
                        newRestaurantReason(l10n, restaurant),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AmansiColors.primarySoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (offer != null) AmansiOfferStrip(title: offer),
          ],
        ),
      ),
    );
  }
}
