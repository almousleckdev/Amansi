import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/restaurant_filter.dart';

class RestaurantFilterBar extends StatelessWidget {
  const RestaurantFilterBar({
    super.key,
    required this.filter,
    required this.onChanged,
    this.chipBackground = AmansiColors.surface,
  });

  final RestaurantFilter filter;
  final ValueChanged<RestaurantFilter> onChanged;
  final Color chipBackground;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chips = [
      (l10n.filterPromotions, filter.withOffers, () => onChanged(filter.copyWith(withOffers: !filter.withOffers))),
      (
        l10n.filterFreeDelivery,
        filter.freeDelivery,
        () => onChanged(filter.copyWith(freeDelivery: !filter.freeDelivery)),
      ),
      (l10n.filterOpenNow, filter.openNow, () => onChanged(filter.copyWith(openNow: !filter.openNow))),
      (l10n.filterTopRated, filter.topRated, () => onChanged(filter.copyWith(topRated: !filter.topRated))),
      (
        l10n.filterTableBooking,
        filter.tableBooking,
        () => onChanged(filter.copyWith(tableBooking: !filter.tableBooking)),
      ),
    ];
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: AmansiSpacing.s),
        itemBuilder: (_, index) {
          final (label, selected, toggle) = chips[index];
          return AmansiFilterChip(label: label, selected: selected, onTap: toggle, backgroundColor: chipBackground);
        },
      ),
    );
  }
}
