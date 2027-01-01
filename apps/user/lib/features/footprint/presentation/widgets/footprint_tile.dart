import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../remembered/presentation/remembered_restaurant_tile.dart';
import '../../data/footprint_entry_dto.dart';

class FootprintTile extends StatelessWidget {
  const FootprintTile({super.key, required this.entry, required this.onOpen, required this.onRemove});

  final FootprintEntryDto entry;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final viewed = DateFormat.yMMMd(locale).add_Hm().format(entry.lastViewedAt.toLocal());
    return RememberedRestaurantTile(
      entry: entry,
      removeIcon: AmansiIcons.close,
      removeColor: AmansiColors.textMuted,
      removeTooltip: l10n.footprintRemoveAction,
      onOpen: onOpen,
      onRemove: onRemove,
      details: Text(
        entry.available ? l10n.footprintViewedAt(viewed) : l10n.wishlistUnavailable,
        style: TextStyle(fontSize: 12, color: entry.available ? AmansiColors.textMuted : AmansiColors.danger),
      ),
    );
  }
}
