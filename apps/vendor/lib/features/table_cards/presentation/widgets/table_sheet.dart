import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../bookings/data/dining_table.dart';
import '../../../bookings/presentation/table_words.dart';
import 'table_action.dart';

class TableSheet extends StatelessWidget {
  const TableSheet({super.key, required this.table});

  static const _codeSize = 180.0;

  final DiningTable table;

  static Future<TableAction?> show(BuildContext context, DiningTable table) => showAmansiModalSheet<TableAction>(
    context: context,
    backgroundColor: AmansiColors.surface,
    builder: (_) => TableSheet(table: table),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void choose(TableAction action) => Navigator.of(context).pop(action);
    final edit = ActionButton.secondary(label: l10n.editTableAction, onPressed: () => choose(TableAction.edit));
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AmansiSpacing.s,
          children: [
            Text(
              table.table.label(l10n),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Text(
              table.table.places(l10n),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
            ),
            if (table.active) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
                child: Center(
                  child: AmansiQrCode(data: table.link, size: _codeSize),
                ),
              ),
              ActionButton(label: l10n.saveCodesAction, onPressed: () => choose(TableAction.save)),
              ActionButton.secondary(label: l10n.printCardAction, onPressed: () => choose(TableAction.print)),
              edit,
              ActionButton.secondary(label: l10n.replaceCodeAction, onPressed: () => choose(TableAction.replace)),
              ActionButton.secondary(
                label: l10n.stopTableAction,
                foregroundColor: AmansiColors.danger,
                onPressed: () => choose(TableAction.stop),
              ),
            ] else ...[
              ActionButton(label: l10n.useTableAction, onPressed: () => choose(TableAction.use)),
              edit,
            ],
          ],
        ),
      ),
    );
  }
}
