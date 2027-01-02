import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/home_shelf.dart';
import '../../../../core/widgets/home_shelf_card.dart';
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

  static const _mostShown = 8;

  Widget _card(BuildContext context, NewRestaurantDto restaurant, LocationOffersDto? offers) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final location = restaurant.location;
    final offer = offers == null ? null : bestOfferLine(l10n, offers, localeName);
    return HomeShelfCard(
      imageUrl: location.businessCoverImageUrl ?? location.businessLogoUrl,
      tag: l10n.newTag,
      title: location.businessDisplayName,
      detail: newRestaurantPlace(restaurant, localeName),
      note: offer ?? newRestaurantReason(l10n, restaurant),
      onTap: () => openRestaurant(context, location.id),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final restaurants = ref.watch(newRestaurantsProvider).valueOrNull ?? const [];
    if (restaurants.isEmpty) return const SizedBox.shrink();
    final offers = ref.watch(newRestaurantOffersProvider).valueOrNull ?? const {};
    return HomeShelf(
      key: const Key('new-restaurants'),
      title: l10n.newRestaurantsTitle,
      action: AmansiTextButton(
        label: l10n.seeAllAction,
        fontSize: 13,
        color: AmansiColors.primarySoft,
        onPressed: () =>
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NewRestaurantsScreen())),
      ),
      children: [
        for (final restaurant in restaurants.take(_mostShown))
          _card(context, restaurant, offers[restaurant.location.id]),
      ],
    );
  }
}
