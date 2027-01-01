import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../remembered/presentation/remembered_restaurant_tile.dart';
import '../../data/wishlist_entry_dto.dart';

class WishlistTile extends StatelessWidget {
  const WishlistTile({super.key, required this.entry, required this.onOpen, required this.onRemove});

  final WishlistEntryDto entry;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rating = entry.ratingAverage;
    final distance = entry.distanceMeters;
    return RememberedRestaurantTile(
      entry: entry,
      removeIcon: AmansiIcons.favoriteFilled,
      removeColor: AmansiColors.danger,
      removeTooltip: l10n.wishlistRemoveAction,
      onOpen: onOpen,
      onRemove: onRemove,
      details: Wrap(
        spacing: AmansiSpacing.s,
        runSpacing: 2,
        children: [
          if (!entry.available)
            Text(l10n.wishlistUnavailable, style: const TextStyle(fontSize: 12, color: AmansiColors.danger))
          else
            Text(
              entry.isOpen ? l10n.openStatusLabel : l10n.closedStatusLabel,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: entry.isOpen ? AmansiColors.success : AmansiColors.textMuted,
              ),
            ),
          if (rating != null)
            Text('★ ${rating.toStringAsFixed(1)} (${entry.ratingCount})', style: const TextStyle(fontSize: 12)),
          if (distance != null)
            Text(
              '${(distance / 1000).toStringAsFixed(1)} km',
              style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
            ),
        ],
      ),
    );
  }
}
