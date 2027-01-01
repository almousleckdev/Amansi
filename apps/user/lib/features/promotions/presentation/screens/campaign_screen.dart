import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/open_restaurant.dart';
import '../../../restaurant/presentation/widgets/menu_product_tile.dart';
import '../../data/campaign_dto.dart';
import '../../data/promoted_dish_dto.dart';
import '../../data/promoted_menu_dto.dart';
import '../promotion_label.dart';
import '../widgets/promoted_row.dart';

class CampaignScreen extends StatelessWidget {
  const CampaignScreen({super.key, required this.campaign, this.onBookTable});

  final CampaignDto campaign;
  final VoidCallback? onBookTable;

  Widget _header(BuildContext context, AppLocalizations l10n, String localeName) => ColoredBox(
    color: AmansiColors.primary,
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AmansiSpacing.s, AmansiSpacing.xs, AmansiSpacing.m, AmansiSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AmansiBackButton(iconColor: AmansiColors.surface),
            Padding(
              padding: const EdgeInsets.only(left: AmansiSpacing.s),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          campaign.headline,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AmansiColors.surface,
                          ),
                        ),
                        Text(
                          [
                            l10n.campaignUntil(lastDayLabel(campaign.until, localeName)),
                            l10n.campaignRestaurantCount(campaign.restaurantCount),
                          ].join(', '),
                          style: const TextStyle(fontSize: 14, color: AmansiColors.surface),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AmansiSpacing.m),
                  const AmansiIcon(AmansiIcons.celebration, color: AmansiColors.accent, size: 56),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _dish(BuildContext context, AppLocalizations l10n, PromotedDishDto dish, String localeName) {
    void open() => openRestaurant(context, dish.restaurant.locationId, dishId: dish.id);
    final promotion = dish.promotion;
    return AmansiDishTile(
      name: dish.name,
      note: dish.restaurant.name,
      imageUrl: dish.imageUrl,
      amount: promotion.price.formatAmount(localeName),
      symbol: promotion.price.symbol,
      formerAmount: dish.formerPrice?.formatAmount(localeName),
      tag: discountLabel(l10n, kind: promotion.kind, value: promotion.value, localeName: localeName),
      onTap: open,
      action: AmansiAddButton(accent: true, onPressed: open, diameter: MenuProductTile.addButtonSize, iconSize: 20),
    );
  }

  Widget _wholeMenu(BuildContext context, AppLocalizations l10n, PromotedMenuDto menu, String localeName) =>
      PromotedRow(
        name: menu.restaurant.name,
        detail: menu.minimumOrder == null
            ? l10n.campaignWholeMenuNoMinimum
            : describeMinimumOrder(l10n, menu.minimumOrder!, localeName),
        imageUrl: menu.restaurant.coverImageUrl ?? menu.restaurant.logoUrl,
        placeholder: AmansiIcons.storefront,
        offer: Text(
          l10n.promotionOnWholeMenu(discountLabel(l10n, kind: menu.kind, value: menu.value, localeName: localeName)),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AmansiColors.primarySoft),
        ),
        onTap: () => openRestaurant(context, menu.restaurant.locationId),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final bookTable = onBookTable;
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      body: Column(
        children: [
          _header(context, l10n, localeName),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.xl),
              children: [
                if (campaign.dishes.isNotEmpty)
                  AmansiSectionCard(
                    title: l10n.campaignDishesTitle,
                    child: Column(
                      spacing: AmansiSpacing.m,
                      children: [for (final dish in campaign.dishes) _dish(context, l10n, dish, localeName)],
                    ),
                  ),
                if (campaign.wholeMenus.isNotEmpty) ...[
                  const SizedBox(height: AmansiSpacing.m),
                  AmansiSectionCard(
                    title: l10n.campaignMenusTitle,
                    child: Column(
                      spacing: AmansiSpacing.m,
                      children: [for (final menu in campaign.wholeMenus) _wholeMenu(context, l10n, menu, localeName)],
                    ),
                  ),
                ],
                if (bookTable != null) ...[
                  const SizedBox(height: AmansiSpacing.m),
                  AmansiSectionCard(
                    child: AmansiListTile(
                      leading: const AmansiIcon(AmansiIcons.table, color: AmansiColors.primary),
                      title: Text(l10n.campaignBookTitle),
                      subtitle: Text(l10n.campaignBookBody),
                      onTap: bookTable,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
