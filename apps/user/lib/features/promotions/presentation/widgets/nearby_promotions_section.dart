import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/presentation/providers/nearby_storefront_list_provider.dart';
import '../../../restaurant/presentation/open_restaurant.dart';
import '../../application/featured_offer.dart';
import '../../data/nearby_promotions_dto.dart';
import '../../data/promoted_dish_dto.dart';
import '../promotion_label.dart';
import '../providers/active_promotions_provider.dart';
import '../providers/nearby_promotions_provider.dart';
import 'promoted_block.dart';
import 'promoted_row.dart';

class NearbyPromotionsSection extends ConsumerWidget {
  const NearbyPromotionsSection({super.key, required this.onSeeAll});

  static const _rows = 2;
  static const _largestTextSideBySide = 1.3;

  final VoidCallback onSeeAll;

  Widget _offerLabel(String label) => Text(
    label,
    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AmansiColors.primarySoft),
  );

  Widget _dishRow(BuildContext context, AppLocalizations l10n, PromotedDishDto dish, String localeName) => PromotedRow(
    name: dish.name,
    detail: dish.restaurant.name,
    imageUrl: dish.imageUrl,
    placeholder: AmansiIcons.restaurant,
    offer: dish.promotion.lowersPrice
        ? AmansiPrice(
            amount: dish.promotion.price.formatAmount(localeName),
            symbol: dish.promotion.price.symbol,
            formerAmount: dish.price.formatAmount(localeName),
            size: 14,
          )
        : _offerLabel(
            discountLabel(l10n, kind: dish.promotion.kind, value: dish.promotion.value, localeName: localeName),
          ),
    onTap: () => openRestaurant(context, dish.restaurant.locationId, dishId: dish.id),
  );

  Widget _restaurantRow(BuildContext context, AppLocalizations l10n, FeaturedOffer offer) => PromotedRow(
    name: offer.location.businessDisplayName,
    detail: offer.location.address,
    imageUrl: offer.location.businessCoverImageUrl ?? offer.location.businessLogoUrl,
    placeholder: AmansiIcons.storefront,
    offer: _offerLabel(offer.label),
    onTap: () => openRestaurant(context, offer.location.id),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final promotions = ref.watch(nearbyPromotionsProvider).valueOrNull ?? NearbyPromotionsDto.none;
    final dishes = promotions.nearby.take(_rows).toList();
    final restaurants = featuredOffers(
      l10n,
      ref.watch(nearbyStorefrontListProvider).valueOrNull ?? const [],
      ref.watch(nearbyOffersProvider).valueOrNull ?? const {},
      localeName,
      limit: _rows - dishes.length,
    );
    final limit = promotions.lowPriceLimit;
    final blocks = [
      if (dishes.isNotEmpty || restaurants.isNotEmpty)
        PromotedBlock(
          key: const Key('promotions-nearby'),
          title: l10n.promotionsNearbyTitle,
          subtitle: l10n.promotionsOpenNow,
          onTap: onSeeAll,
          rows: [
            for (final dish in dishes) _dishRow(context, l10n, dish, localeName),
            for (final offer in restaurants) _restaurantRow(context, l10n, offer),
          ],
        ),
      if (limit != null && promotions.lowPrices.isNotEmpty)
        PromotedBlock(
          key: const Key('low-prices'),
          title: l10n.lowPricesTitle,
          subtitle: l10n.lowPricesUpTo(limit.format(localeName)),
          rows: [for (final dish in promotions.lowPrices.take(_rows)) _dishRow(context, l10n, dish, localeName)],
        ),
    ];
    if (blocks.isEmpty) return const SizedBox.shrink();
    final stacked = MediaQuery.textScalerOf(context).scale(1) > _largestTextSideBySide;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m - 4, AmansiSpacing.m, 0),
      child: stacked
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AmansiSpacing.s + 2, children: blocks)
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AmansiSpacing.s + 2,
                children: [for (final block in blocks) Expanded(child: block)],
              ),
            ),
    );
  }
}
