import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../bookings/data/dining_table.dart';
import '../../../bookings/presentation/table_words.dart';
import 'table_code_choice.dart';

class TableCodeSheet extends StatelessWidget {
  const TableCodeSheet({super.key, required this.table});

  static const _codeSize = 200.0;

  final DiningTable table;

  static Future<TableCodeChoice?> show(BuildContext context, DiningTable table) =>
      showAmansiModalSheet<TableCodeChoice>(
        context: context,
        backgroundColor: AmansiColors.surface,
        builder: (_) => TableCodeSheet(table: table),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void choose(TableCodeChoice choice) => Navigator.of(context).pop(choice);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AmansiSpacing.m,
          children: [
            Text(
              table.table.label(l10n),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Center(
              child: AmansiQrCode(data: table.link, size: _codeSize),
            ),
            ActionButton(label: l10n.printCardAction, onPressed: () => choose(TableCodeChoice.print)),
            ActionButton.secondary(label: l10n.replaceCodeAction, onPressed: () => choose(TableCodeChoice.replace)),
          ],
        ),
      ),
    );
  }
}
