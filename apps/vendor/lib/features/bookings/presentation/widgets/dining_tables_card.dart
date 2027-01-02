import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dining_table.dart';
import '../table_words.dart';
import 'dining_table_tile.dart';
import 'dining_table_tiles.dart';

class DiningTablesCard extends StatelessWidget {
  const DiningTablesCard({super.key, required this.title, required this.subtitle, required this.tables, this.onOpen});

  static const _tileWidth = 76.0;
  static const _tileHeight = 60.0;

  final String title;
  final String subtitle;
  final List<DiningTable> tables;
  final ValueChanged<DiningTable>? onOpen;

  Widget _tile(AppLocalizations l10n, DiningTable table) {
    final onOpen = this.onOpen;
    final color = table.active ? AmansiColors.primary : AmansiColors.textMuted;
    return DiningTableTile(
      key: ValueKey(table.table.id),
      label: '${table.table.label(l10n)}, ${table.table.places(l10n)}',
      filled: table.active,
      onTap: onOpen == null ? null : () => onOpen(table),
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(AmansiSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${table.table.number}',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color),
              ),
              Text(l10n.placesCount(table.table.seats), style: TextStyle(fontSize: 11, color: color)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      title: title,
      subtitle: subtitle,
      child: DiningTableTiles(
        tileWidth: _tileWidth,
        tileHeight: _tileHeight,
        children: [for (final table in tables) _tile(l10n, table)],
      ),
    );
  }
}
