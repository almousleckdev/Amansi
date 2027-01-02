import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/table_share.dart';
import '../../data/table_visit.dart';
import '../pay_table_bill.dart';
import '../table_error_message.dart';

class CashAskedCard extends StatefulWidget {
  const CashAskedCard({super.key, required this.visit});

  final TableVisit visit;

  @override
  State<CashAskedCard> createState() => _CashAskedCardState();
}

class _CashAskedCardState extends State<CashAskedCard> {
  late final TableShare _share = widget.visit.cashShare!;
  bool _starting = false;

  Future<void> _payInApp() async {
    setState(() => _starting = true);
    try {
      await payTableBill(context, widget.visit.id, _share);
    } on ApiException catch (failure) {
      if (mounted) showAmansiMessage(context, tableErrorMessage(context, failure), tone: AmansiMessageTone.error);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      title: l10n.tableCashAskedTitle,
      subtitle: l10n.tableCashAskedMessage(_share.amount.format(l10n.localeName)),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: AmansiTextButton(
          label: l10n.tablePayInAppAction,
          onPressed: _starting ? null : () => unawaited(_payInApp()),
        ),
      ),
    );
  }
}
