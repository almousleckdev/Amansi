import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dining_table.dart';
import '../table_words.dart';
import 'dining_table_tile.dart';

class DiningTableRow extends StatelessWidget {
  const DiningTableRow({
    super.key,
    required this.table,
    required this.onOpen,
    required this.onCode,
    required this.onUse,
  });

  static const _numberSize = 44.0;

  final DiningTable table;
  final VoidCallback onOpen;
  final VoidCallback onCode;
  final ValueChanged<bool> onUse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final number = table.table.number;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: AmansiTappable(
              onTap: onOpen,
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: _numberSize,
                    child: DiningTableTile(
                      label: '$number',
                      filled: table.active,
                      onTap: onOpen,
                      child: FittedBox(
                        child: Text(
                          '$number',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: table.active ? AmansiColors.primary : AmansiColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AmansiSpacing.s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          table.table.label(l10n),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          table.table.places(l10n),
                          style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (table.active)
            AmansiIconButton(icon: AmansiIcons.qrCode, tooltip: l10n.tableCodeAction(number), onPressed: onCode),
          Semantics(
            label: l10n.useTableLabel(number),
            child: AmansiSwitch(value: table.active, onChanged: onUse),
          ),
        ],
      ),
    );
  }
}
