import 'package:flutter/widgets.dart';
import 'package:amansi_design_system/amansi_design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_choice.dart';
import '../table_words.dart';
import 'dining_table_tile.dart';

class TableChoiceTile extends StatelessWidget {
  const TableChoiceTile({
    super.key,
    required this.choice,
    required this.current,
    required this.selected,
    required this.onTap,
  });

  final TableChoice choice;
  final bool current;
  final bool selected;
  final VoidCallback onTap;

  String _state(AppLocalizations l10n) {
    if (!choice.free) return l10n.tableTaken;
    return current && !selected ? l10n.currentTable : l10n.placesCount(choice.table.seats);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = selected ? AmansiColors.surface : (choice.free ? AmansiColors.textPrimary : AmansiColors.textMuted);
    return DiningTableTile(
      label: '${choice.table.label(l10n)}, ${_state(l10n)}',
      filled: choice.free,
      selected: selected,
      onTap: choice.free ? onTap : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${choice.table.number}',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: color),
          ),
          Text(
            _state(l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: color),
          ),
        ],
      ),
    );
  }
}
