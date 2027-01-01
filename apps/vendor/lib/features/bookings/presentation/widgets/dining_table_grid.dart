import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dining_table.dart';
import '../table_words.dart';
import 'dining_table_tile.dart';

class DiningTableGrid extends StatelessWidget {
  const DiningTableGrid({super.key, required this.tables, required this.onOpen, this.addLabel, this.onAdd});

  static const _tileWidth = 60.0;
  static const _tileHeight = 48.0;

  final List<DiningTable> tables;
  final ValueChanged<DiningTable> onOpen;
  final String? addLabel;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GridView(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: _tileWidth,
        mainAxisExtent: _tileHeight,
        mainAxisSpacing: AmansiSpacing.s,
        crossAxisSpacing: AmansiSpacing.s,
      ),
      children: [
        for (final table in tables)
          DiningTableTile(
            key: ValueKey(table.table.id),
            label: '${table.table.label(l10n)}, ${table.table.places(l10n)}',
            filled: table.active,
            onTap: () => onOpen(table),
            child: Text(
              '${table.table.number}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: table.active ? AmansiColors.primary : AmansiColors.textMuted,
              ),
            ),
          ),
        if (addLabel case final addLabel?)
          DiningTableTile(
            label: addLabel,
            filled: false,
            onTap: onAdd,
            child: const AmansiIcon(AmansiIcons.add, size: 22, color: AmansiColors.primarySoft),
          ),
      ],
    );
  }
}
