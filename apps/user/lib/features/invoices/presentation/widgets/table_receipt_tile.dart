import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../table_visit/data/table_visit.dart';
import '../../../table_visit/presentation/screens/table_receipt_screen.dart';
import 'receipt_tile.dart';

class TableReceiptTile extends StatelessWidget {
  const TableReceiptTile({super.key, required this.visit});

  final TableVisit visit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ReceiptTile(
      logoUrl: visit.restaurant.logoUrl,
      name: visit.restaurant.businessName,
      detail:
          '${l10n.tableNumber(visit.tableNumber)} · ${DateFormat.yMMMd(l10n.localeName).format(visit.openedAt.toLocal())}',
      total: visit.paidByMe,
      onOpen: () =>
          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TableReceiptScreen(visit: visit))),
    );
  }
}
