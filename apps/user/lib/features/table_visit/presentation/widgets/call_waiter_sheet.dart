import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';

class CallWaiterSheet extends StatefulWidget {
  const CallWaiterSheet({super.key});

  @override
  State<CallWaiterSheet> createState() => _CallWaiterSheetState();
}

class _CallWaiterSheetState extends State<CallWaiterSheet> {
  TableCallReason _reason = TableCallReason.question;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final strings = TableOrderStrings.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.tableCallWaiterTitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: AmansiSpacing.s),
          for (final reason in TableCallReason.values)
            AmansiSelectionTile(
              title: strings.callReason(reason),
              selected: reason == _reason,
              multiple: false,
              onChanged: () => setState(() => _reason = reason),
            ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiButton(label: l10n.tableCallWaiterAction, onPressed: () => Navigator.of(context).pop(_reason)),
        ],
      ),
    );
  }
}
