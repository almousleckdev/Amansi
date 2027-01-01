import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/open_restaurant.dart';
import '../../data/location_offers_dto.dart';
import '../../data/new_restaurant_dto.dart';
import '../new_restaurant_words.dart';
import '../promotion_label.dart';
import '../providers/new_restaurants_provider.dart';
import '../screens/new_restaurants_screen.dart';

class NewRestaurantsRow extends ConsumerWidget {
  const NewRestaurantsRow({super.key});

  static const _cardWidth = 168.0;
  static const _photoWidth = 148.0;
  static const _photoHeight = 84.0;
  static const _mostShown = 8;

  Widget _card(BuildContext context, NewRestaurantDto restaurant, LocationOffersDto? offers) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final location = restaurant.location;
    final offer = offers == null ? null : bestOfferLine(l10n, offers, localeName);
    return AmansiTappable(
      onTap: () => openRestaurant(context, location.id),
      child: Container(
        width: _cardWidth,
        padding: const EdgeInsets.all(AmansiSpacing.s + 1),
        decoration: BoxDecoration(
          color: AmansiColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AmansiColors.shimmerBase),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AmansiTaggedImage(
              url: location.businessCoverImageUrl ?? location.businessLogoUrl,
              size: _photoWidth,
              height: _photoHeight,
              tag: l10n.newTag,
              borderRadius: 10,
            ),
            const SizedBox(height: AmansiSpacing.s),
            Text(
              location.businessDisplayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            Text(
              newRestaurantPlace(restaurant, localeName),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, color: AmansiColors.textMuted),
            ),
            Text(
              offer ?? newRestaurantReason(l10n, restaurant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AmansiColors.primarySoft),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final restaurants = ref.watch(newRestaurantsProvider).valueOrNull ?? const [];
    if (restaurants.isEmpty) return const SizedBox.shrink();
    final offers = ref.watch(newRestaurantOffersProvider).valueOrNull ?? const {};
    return Column(
      key: const Key('new-restaurants'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.s),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.newRestaurantsTitle,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              AmansiTextButton(
                label: l10n.seeAllAction,
                fontSize: 13,
                color: AmansiColors.primarySoft,
                onPressed: () =>
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NewRestaurantsScreen())),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AmansiSpacing.s + 2,
            children: [
              for (final restaurant in restaurants.take(_mostShown))
                _card(context, restaurant, offers[restaurant.location.id]),
            ],
          ),
        ),
      ],
    );
  }
}
