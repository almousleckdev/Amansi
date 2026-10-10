import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/wishlist_entry_dto.dart';

class WishlistTile extends StatelessWidget {
  const WishlistTile({super.key, required this.entry, required this.onOpen, required this.onRemove});

  static const removeKey = Key('wishlist_tile_remove');

  final WishlistEntryDto entry;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rating = entry.ratingAverage;
    final distance = entry.distanceMeters;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 12, offset: Offset(0, 3))],
      ),
      child: AmansiTappable(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(AmansiSpacing.m - 2),
          child: Row(
            children: [
              AmansiAvatar(
                imageUrl: entry.logoUrl,
                size: 56,
                backgroundColor: AmansiColors.surfaceMuted,
                placeholder: AmansiIcons.restaurant,
              ),
              const SizedBox(width: AmansiSpacing.m - 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    if (entry.address != null)
                      Text(
                        entry.address!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                      ),
                    const SizedBox(height: AmansiSpacing.xs),
                    Wrap(
                      spacing: AmansiSpacing.s,
                      runSpacing: 2,
                      children: [
                        if (!entry.available)
                          Text(
                            l10n.wishlistUnavailable,
                            style: const TextStyle(fontSize: 12, color: AmansiColors.danger),
                          )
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
                          Text(
                            '★ ${rating.toStringAsFixed(1)} (${entry.ratingCount})',
                            style: const TextStyle(fontSize: 12),
                          ),
                        if (distance != null)
                          Text(
                            '${(distance / 1000).toStringAsFixed(1)} km',
                            style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              AmansiIconButton(
                key: removeKey,
                icon: AmansiIcons.favoriteFilled,
                color: AmansiColors.danger,
                tooltip: l10n.wishlistRemoveAction,
                onPressed: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
