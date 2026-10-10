import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/footprint_entry_dto.dart';

class FootprintTile extends StatelessWidget {
  const FootprintTile({super.key, required this.entry, required this.onOpen, required this.onRemove});

  static const removeKey = Key('footprint_tile_remove');

  final FootprintEntryDto entry;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final viewed = DateFormat.yMMMd(locale).add_Hm().format(entry.lastViewedAt.toLocal());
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
                    Text(
                      entry.available ? l10n.footprintViewedAt(viewed) : l10n.wishlistUnavailable,
                      style: TextStyle(
                        fontSize: 12,
                        color: entry.available ? AmansiColors.textMuted : AmansiColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
              AmansiIconButton(
                key: removeKey,
                icon: AmansiIcons.close,
                color: AmansiColors.textMuted,
                tooltip: l10n.footprintRemoveAction,
                onPressed: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
