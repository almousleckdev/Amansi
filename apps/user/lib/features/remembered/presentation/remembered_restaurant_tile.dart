import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../data/remembered_restaurant_dto.dart';

class RememberedRestaurantTile extends StatelessWidget {
  const RememberedRestaurantTile({
    super.key,
    required this.entry,
    required this.details,
    required this.removeIcon,
    required this.removeColor,
    required this.removeTooltip,
    required this.onOpen,
    required this.onRemove,
  });

  static const removeKey = Key('remembered_restaurant_remove');

  final RememberedRestaurantDto entry;
  final Widget details;
  final AmansiIconData removeIcon;
  final Color removeColor;
  final String removeTooltip;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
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
                    details,
                  ],
                ),
              ),
              AmansiIconButton(
                key: removeKey,
                icon: removeIcon,
                color: removeColor,
                tooltip: removeTooltip,
                onPressed: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
